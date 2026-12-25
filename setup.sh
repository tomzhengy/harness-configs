#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC_DIR="$SCRIPT_DIR/claude-code"
CLAUDE_DIR="$HOME/.claude"
MARKER="<!-- harness-configs -->"
END_MARKER="<!-- /harness-configs -->"
MODE="copy"
BACKUP_DIR=""

# parse args
for arg in "$@"; do
    case "$arg" in
        --link) MODE="link" ;;
        --help|-h)
            echo "usage: ./setup.sh [--link]"
            echo ""
            echo "  --link    symlink files instead of copying (for repo authors)"
            echo ""
            echo "installs claude code configs into ~/.claude/"
            exit 0
            ;;
        *)
            echo "unknown option: $arg"
            exit 1
            ;;
    esac
done

# check dependencies
if ! command -v jq &>/dev/null; then
    echo "error: jq is required but not installed."
    echo "  macOS:  brew install jq"
    echo "  linux:  sudo apt-get install jq"
    exit 1
fi

backup_file() {
    local path="$1"
    [ -f "$path" ] || return 0
    [ -L "$path" ] && return 0  # skip symlinks
    if [ -z "$BACKUP_DIR" ]; then
        BACKUP_DIR="$CLAUDE_DIR/backups/harness-$(date +%Y%m%d-%H%M%S)"
        mkdir -p "$BACKUP_DIR"
    fi
    cp "$path" "$BACKUP_DIR/$(basename "$path")"
    echo "  backed up $(basename "$path") -> $BACKUP_DIR/"
}

install_file() {
    local src="$1" dest="$2"
    if [ "$MODE" = "link" ]; then
        ln -sf "$src" "$dest"
        echo "  linked $(basename "$dest")"
    else
        cp -f "$src" "$dest"
        echo "  copied $(basename "$dest")"
    fi
}

echo "harness-configs setup ($MODE mode)"
echo "=================================="
echo ""

# create target directories
mkdir -p "$CLAUDE_DIR" "$CLAUDE_DIR/skills"

# --- settings.json ---
echo "settings.json:"
TARGET_SETTINGS="$CLAUDE_DIR/settings.json"
SOURCE_SETTINGS="$SRC_DIR/config/settings.json"

if [ "$MODE" = "link" ]; then
    backup_file "$TARGET_SETTINGS"
    rm -f "$TARGET_SETTINGS"
    ln -sf "$SOURCE_SETTINGS" "$TARGET_SETTINGS"
    echo "  linked settings.json"
elif [ ! -f "$TARGET_SETTINGS" ]; then
    cp "$SOURCE_SETTINGS" "$TARGET_SETTINGS"
    echo "  copied settings.json (new install)"
else
    backup_file "$TARGET_SETTINGS"
    # remove the old harness lint hook and proxy routing, preserving custom values
    legacy_lint="[ -f bun.lockb ] && grep -q '\"lint\"' package.json 2>/dev/null && bun run lint 2>/dev/null || true"
    jq -s --arg legacy_lint "$legacy_lint" '
        # the proxy at this address is no longer part of the harness
        def drop_legacy_proxy:
            if .env.ANTHROPIC_BASE_URL? == "http://127.0.0.1:8317" then
                del(.env.ANTHROPIC_BASE_URL) |
                if .env.ANTHROPIC_CUSTOM_MODEL_OPTION == "gpt-5.6-sol" then
                    .env |= with_entries(select(.key | startswith("ANTHROPIC_CUSTOM_MODEL_OPTION") | not))
                else . end |
                if .env.CLAUDE_CODE_MAX_CONTEXT_TOKENS == "372000" then del(.env.CLAUDE_CODE_MAX_CONTEXT_TOKENS) else . end |
                if .model == "claude-fable-5[1m]" then del(.model) else . end |
                if .model == "gpt-5.6-sol" then del(.model) else . end |
                if .effortLevel == "high" then del(.effortLevel) else . end
            else . end;

        (.[0] | drop_legacy_proxy | del(.hooks.PostToolUse[]? | select(.matcher == "Edit|Write") |
            .hooks[]? | select(. == {type: "command", command: $legacy_lint}))) as $base | .[1] as $patch |

        # merge permissions.allow: union
        (($base.permissions.allow // []) + (($patch.permissions.allow // []) - ($base.permissions.allow // []))) as $merged_allow |

        # merge permissions.deny: union
        (($base.permissions.deny // []) + (($patch.permissions.deny // []) - ($base.permissions.deny // []))) as $merged_deny |

        # merge hooks by event type, deduplicate by matcher
        (($base.hooks // {}) | keys) as $bk |
        (($patch.hooks // {}) | keys) as $pk |
        (($bk + $pk) | unique) as $all_keys |
        (reduce $all_keys[] as $key (
            {};
            .[$key] = (
                (($base.hooks // {})[$key] // []) as $bh |
                (($patch.hooks // {})[$key] // []) as $ph |
                $bh + [$ph[] | select(. as $p | ($bh | map(select(.matcher == $p.matcher)) | length) == 0)]
            )
        )) as $merged_hooks |

        # merge objects additively
        (($base.enabledPlugins // {}) * ($patch.enabledPlugins // {})) as $merged_plugins |
        (($base.extraKnownMarketplaces // {}) * ($patch.extraKnownMarketplaces // {})) as $merged_markets |

        # base * patch for scalars, then overlay merged collections
        $base * $patch |
        .permissions.allow = $merged_allow |
        .permissions.deny = $merged_deny |
        .hooks = $merged_hooks |
        .enabledPlugins = $merged_plugins |
        .extraKnownMarketplaces = $merged_markets
    ' "$TARGET_SETTINGS" "$SOURCE_SETTINGS" > "$TARGET_SETTINGS.tmp" \
        && mv "$TARGET_SETTINGS.tmp" "$TARGET_SETTINGS"
    echo "  merged into existing settings.json"
fi
echo ""

# --- keybindings.json ---
echo "keybindings.json:"
TARGET_KEYBINDINGS="$CLAUDE_DIR/keybindings.json"
SOURCE_KEYBINDINGS="$SRC_DIR/config/keybindings.json"

if [ "$MODE" = "link" ]; then
    backup_file "$TARGET_KEYBINDINGS"
    rm -f "$TARGET_KEYBINDINGS"
    ln -sf "$SOURCE_KEYBINDINGS" "$TARGET_KEYBINDINGS"
    echo "  linked keybindings.json"
elif [ ! -f "$TARGET_KEYBINDINGS" ]; then
    cp "$SOURCE_KEYBINDINGS" "$TARGET_KEYBINDINGS"
    echo "  copied keybindings.json (new install)"
else
    backup_file "$TARGET_KEYBINDINGS"
    jq -s '
        .[0] as $base | .[1] as $patch |

        # collect bindings blocks from each
        ([$base.bindings[]?]) as $bb |
        ([$patch.bindings[]?]) as $pb |

        # union of contexts, base order first then any new patch contexts
        (([$bb[].context] + [$pb[].context]) | unique) as $ctxs |

        # base * patch for top-level scalars (schema/docs), then rebuild bindings
        ($base * $patch) |
        .bindings = [ $ctxs[] as $c |
            {
                context: $c,
                bindings: (
                    (($bb | map(select(.context == $c)) | .[0].bindings) // {}) *
                    (($pb | map(select(.context == $c)) | .[0].bindings) // {})
                )
            }
        ]
    ' "$TARGET_KEYBINDINGS" "$SOURCE_KEYBINDINGS" > "$TARGET_KEYBINDINGS.tmp" \
        && mv "$TARGET_KEYBINDINGS.tmp" "$TARGET_KEYBINDINGS"
    echo "  merged into existing keybindings.json"
fi
echo ""

# --- CLAUDE.md ---
echo "CLAUDE.md:"
TARGET_CLAUDE="$CLAUDE_DIR/CLAUDE.md"
SOURCE_CLAUDE="$SRC_DIR/config/CLAUDE.md"

if [ "$MODE" = "link" ]; then
    backup_file "$TARGET_CLAUDE"
    rm -f "$TARGET_CLAUDE"
    ln -sf "$SOURCE_CLAUDE" "$TARGET_CLAUDE"
    echo "  linked CLAUDE.md"
elif [ ! -f "$TARGET_CLAUDE" ]; then
    {
        echo "$MARKER"
        cat "$SOURCE_CLAUDE"
        echo ""
        echo "$END_MARKER"
    } > "$TARGET_CLAUDE"
    echo "  created CLAUDE.md"
else
    backup_file "$TARGET_CLAUDE"
    # strip existing harness-configs block if present
    if grep -qF "$MARKER" "$TARGET_CLAUDE"; then
        # use | as the sed address delimiter since END_MARKER contains a /
        sed -i.bak "\|$MARKER|,\|$END_MARKER|d" "$TARGET_CLAUDE"
        rm -f "$TARGET_CLAUDE.bak"
        echo "  replaced existing harness-configs block"
    else
        echo "  appended harness-configs block"
    fi
    {
        echo ""
        echo "$MARKER"
        cat "$SOURCE_CLAUDE"
        echo ""
        echo "$END_MARKER"
    } >> "$TARGET_CLAUDE"
fi
echo ""

# --- statusline-command.sh ---
echo "statusline-command.sh:"
install_file "$SRC_DIR/config/statusline-command.sh" "$CLAUDE_DIR/statusline-command.sh"
chmod +x "$CLAUDE_DIR/statusline-command.sh"
echo ""

# --- expose-worktrees.sh (SessionStart hook) ---
echo "expose-worktrees.sh:"
install_file "$SRC_DIR/config/expose-worktrees.sh" "$CLAUDE_DIR/expose-worktrees.sh"
chmod +x "$CLAUDE_DIR/expose-worktrees.sh"
echo ""

# --- skills ---
# shared with codex
echo "skills:"
for skill_dir in "$SRC_DIR/../codex/skills/"*/; do
    [ -d "$skill_dir" ] || continue
    skill_name="$(basename "$skill_dir")"
    if [ "$MODE" = "link" ]; then
        rm -rf "$CLAUDE_DIR/skills/$skill_name"
        ln -sfn "${skill_dir%/}" "$CLAUDE_DIR/skills/$skill_name"
        echo "  linked skills/$skill_name"
    else
        mkdir -p "$CLAUDE_DIR/skills/$skill_name"
        # recurse into subdirs so helper scripts (e.g. scripts/) install too, not just top-level files
        while IFS= read -r file; do
            rel="${file#"$skill_dir"}"
            dest="$CLAUDE_DIR/skills/$skill_name/$rel"
            mkdir -p "$(dirname "$dest")"
            install_file "$file" "$dest"
            # preserve the exec bit on vendored helper scripts
            if [ -x "$file" ]; then chmod +x "$dest"; fi
        done < <(find "$skill_dir" -type f)
    fi
done
echo ""

# --- summary ---
echo "=================================="
echo "done!"
if [ -n "$BACKUP_DIR" ]; then
    echo "backups: $BACKUP_DIR"
fi
echo ""
echo "note: for MCP servers (github), merge claude-code/config/mcp.json"
echo "entries into ~/.claude.json manually with your API keys."
