# omarchy-desktop-groups

Isolated **desktop groups** ("bands of 10") for [Hyprland](https://hyprland.org/) +
[Waybar](https://github.com/Alexays/Waybar). Reuse the `Super+1…0` number row across
several independent sets of desktops — switch to a fresh band without closing the
windows on the old one.

Built on an [Omarchy](https://omarchy.org/) setup, but it's just a Bash script plus
config snippets, so it works on any Hyprland + Waybar install. **No extra packages.**

![Desktop groups — the number row maps onto whichever group you're in](docs/demo.gif)

```
Group 1:  ● ○ ○     Super+1…0 → desktops  1…10
Group 2:  ○ ● ○     Super+1…0 → desktops 11…20
Group 3:  ○ ○ ●     Super+1…0 → desktops 21…30
```

The number keys always act on the **current** group's band. Jump to another group and
the same keys point at a fresh set of desktops — your old windows stay exactly where
they were.

## Features

- **Bands of 10** — group *g* owns desktops `(g-1)*10+1 … g*10`; the current group is
  derived from the focused desktop, so there's no mode to get out of sync.
- **Remembers your place** — switching groups returns you to the last desktop you used
  in that group.
- **True isolation** — incidental navigation (`Super+Tab`, scroll, "former desktop")
  stays *within* the current group; you can only cross groups on purpose.
- **Bounded** — every desktop id is clamped to the groups that exist, so no key (or stray
  manual call) can strand a window on a phantom group.
- **Focused Waybar** — the bar shows only the current group's desktops, with a `●○○`
  group indicator you can click/scroll to switch groups.
- **Move windows across groups** — `Super+Ctrl+Shift+1/2/3` sends the focused window to
  another group and follows it there.
- **Self-healing** — a login hook re-applies the visibility filter after a reboot.

## Requirements

`hyprland`, `waybar` (≥ 0.14 for `ignore-workspaces`), `jq`, `bash`.

## Install

```sh
git clone https://github.com/<you>/omarchy-desktop-groups.git
cd omarchy-desktop-groups
./install.sh          # copies bin/omarchy-wsgroup -> ~/.local/bin (nothing else)
```

`install.sh` deliberately does **not** edit your Hyprland/Waybar config. Merge the
snippets in [`examples/`](examples/) into your own files:

| Snippet | Merge into |
| --- | --- |
| `examples/hypr-bindings.conf` | `~/.config/hypr/bindings.conf` (append) |
| `examples/hypr-autostart.conf` | `~/.config/hypr/autostart.conf` (append) |
| `examples/waybar-config.snippet.jsonc` | `~/.config/waybar/config.jsonc` (merge the 3 marked pieces) |
| `examples/waybar-style.css` | `~/.config/waybar/style.css` (append) |

Then reload:

```sh
hyprctl reload && killall -SIGUSR2 waybar
```

## Keybindings

| Keys | Action |
| --- | --- |
| `Super+1…0` | Desktop 1–10 **in current group** |
| `Super+Shift+1…0` | Move window to a desktop **in current group** |
| `Super+Alt+Shift+1…0` | Silently move window to a desktop **in current group** (no follow) |
| `Super+Ctrl+1/2/3` | **Jump** to group 1/2/3 |
| `Super+Ctrl+Shift+1/2/3` | **Send** focused window to group 1/2/3 (and follow) |
| `Super+Tab` / `Super+Shift+Tab` / scroll | Cycle desktops **within current group** |
| `●○○` Waybar indicator | Click / right-click / scroll to switch groups |

## Configuration

Edit the constants at the top of `bin/omarchy-wsgroup`:

| Variable | Default | Meaning |
| --- | --- | --- |
| `GROUP_COUNT` | `3` | Number of desktop groups |
| `PER_GROUP` | `10` | Desktops per group (the number row) |
| `WAYBAR_SIGNAL` | `11` | `SIGRTMIN+N` the `custom/wsgroup` module listens on |

If you change `GROUP_COUNT` or `PER_GROUP`, extend the `format-icons` and update the
group keys in the Hyprland snippet to match.

## How it works

- **Current group** is computed from the focused desktop id: `group = (id-1)/10 + 1`.
  Nothing to keep in sync.
- **`hyprctl`** does the desktop switching/window moves; state (last desktop per group)
  lives in `~/.local/state/omarchy/wsgroup.state`.
- **Visibility** is the Waybar `hyprland/workspaces` `ignore-workspaces` regex, which the
  script rewrites to hide every band except the current one, then reloads Waybar with
  `SIGUSR2` so it re-reads the config. The native module is kept (per-app icons and
  clickable pills are preserved) — it's just filtered.

### Trade-offs

- Switching groups briefly reloads Waybar (a quick flicker) — the cost of re-applying the
  visibility filter. Same-group actions don't reload.
- `Super+Ctrl+Tab` is "previous desktop in group", not a true cross-session "last
  workspace" (which would leak across groups).
- `Tab`/scroll only visit desktops that already exist in the band; use `Super+1…0` to
  open a fresh empty one.

## Uninstall

```sh
rm ~/.local/bin/omarchy-wsgroup
```

…then remove the snippet blocks you added to your Hyprland/Waybar config and reload.

## License

MIT — see [LICENSE](LICENSE).
