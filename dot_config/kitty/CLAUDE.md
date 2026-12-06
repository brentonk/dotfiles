# Kitty Configuration

Primary terminal as of July 2026 (`Mod+Return` in niri; wezterm is secondary).

## Files

- `kitty.conf` — rendered from a chezmoi **template** (`dot_config/kitty/kitty.conf.tmpl`). **Edit the template, never the rendered file.** Templating is OS-level only (the Linux-gated remote-control block); host-specific font/size/opacity deviations do NOT belong in the template — they go in that host's `kitty.local.conf`.
- `collections/<name>.conf` — chezmoi-managed (plain) theme-collection palettes, **colors only** (never opacity/fonts). The active one is selected per-host by `~/.config/theme.local` (one collection name; NOT chezmoi-managed) via `geninclude theme-collection.py`; missing file or unknown name falls back to `flexoki-dark`. Each collection pairs with an nvim colorscheme in the registry in `nvim/lua/plugins/COLORS.lua` — add both halves when creating a collection. `flexoki-dark` is the mbadolato/iTerm2-Color-Schemes kitty port, matching wezterm's built-in `flexoki-dark` exactly (wezterm stays pinned to it).
- `theme-collection.py` — the `geninclude` generator (managed, executable; requires kitty ≥ 0.35). Reads `theme.local`, prints the include line; run it by hand to debug. **Never use `kitten themes` to apply a theme** — it would re-inject a marker block into the rendered `kitty.conf`; `kitty +kitten themes --dump-theme "<name>" > collections/<new>.conf` is the authoring tool for new collections.
- `kitty.local.conf` — per-host overrides (font size, opacity, anything), loaded **last** via `globinclude` so it wins over everything, including the theme collection. NOT chezmoi-managed (listed in `.chezmoiignore`) — never add it. Mirrors wezterm's `*.local` convention. Gotcha for non-Linux hosts: the shared defaults name Linux-only font variants, so a host overriding `font_family` should also set `italic_font`/`bold_font`/`bold_italic_font` (to `auto` to let kitty derive them from the family). Useful formula: integer-px font sizes are `pt = px * 72 / (96 * scale)` at the compositor's scale factor.
- `kitty.conf.bak` — stale unmanaged backup (old Iosevka/gruvbox config); ignore.

## Fonts

The font stack (JetBrainsMono NF **Thin** regular, **Light** as "bold") is deliberate — it is the reference look that wezterm's font config was once matched against. Do not change weights or family without being asked.

Exception: hosts running a light collection (e.g. `catppuccin-latte` in too-bright offices) deliberately bump to **Regular**/**SemiBold** via `kitty.local.conf`. Dark-on-light lacks the halation that visually fattens thin strokes on dark backgrounds, so Thin/Light reads anemic on a light theme.

## Remote control / opacity toggle

On Linux, `kitty.conf` sets `allow_remote_control socket-only` with a per-process socket at `$XDG_RUNTIME_DIR/kitty-{kitty_pid}.sock`. Consumer: `~/.config/niri/scripts/toggle_opacity.sh` (`Mod+Shift+T`), which sets all running kitties opaque/translucent in lockstep with wezterm's state-file toggle.

Gotchas:
- `listen_on` cannot be enabled by config reload (`ctrl+shift+f5`/SIGUSR1) — kitty must be fully restarted for the socket to appear.
- `kitten @ set-background-opacity default` silently means opacity **0** (fully transparent) as of kitty 0.47 — always send explicit numeric values.
