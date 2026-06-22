#!/usr/bin/env bash
# Installer for omarchy-wsgroup (desktop groups for Hyprland + Waybar).
#
# This ONLY installs the script into ~/.local/bin. It does NOT touch your
# Hyprland or Waybar config — merging those is a manual step (see README),
# because your configs are personal and we won't overwrite them for you.
set -euo pipefail

src_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin_dir="${XDG_BIN_HOME:-$HOME/.local/bin}"

mkdir -p "$bin_dir"
install -m 0755 "$src_dir/bin/omarchy-wsgroup" "$bin_dir/omarchy-wsgroup"
echo "✓ installed: $bin_dir/omarchy-wsgroup"

# Dependency sanity check (don't install anything — just warn).
for dep in hyprctl waybar jq; do
  command -v "$dep" >/dev/null 2>&1 || echo "⚠ missing dependency: $dep"
done

case ":$PATH:" in
  *":$bin_dir:"*) : ;;
  *) echo "⚠ $bin_dir is not on your PATH — add it so the keybindings can find the script." ;;
esac

cat <<'EOF'

Next (manual) steps — merge the example snippets into your own config:
  • examples/hypr-bindings.conf        -> append to ~/.config/hypr/bindings.conf
  • examples/hypr-autostart.conf       -> append to ~/.config/hypr/autostart.conf
  • examples/waybar-config.snippet.jsonc -> merge into ~/.config/waybar/config.jsonc
  • examples/waybar-style.css          -> append to ~/.config/waybar/style.css

Then reload:  hyprctl reload  &&  killall -SIGUSR2 waybar
EOF
