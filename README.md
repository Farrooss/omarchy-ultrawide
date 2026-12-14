# omarchy-ultrawide

Settings for using [Omarchy](https://omarchy.org) on a 32:9 super-ultrawide
monitor (made on a Samsung Odyssey G9, 5120x1440). Omarchy's defaults are built
for 16:9 screens: one window stretched across 49 inches is hard to read, and
two side by side are still very wide. This keeps windows at a comfortable width
and makes moving between them and between desktops quick.

![Demo: one window centered, then two, then three in thirds; Super+R cycling a width; sliding between desktops](media/demo.gif)

## What you get

**Three windows side by side.** Every desktop uses Hyprland's side-scrolling
layout, with each window a column a third of the screen wide. A fourth scrolls
in from the edge. There are no gaps and only a 1px border.

![Three windows, each a third of the screen](media/three-columns.png)

**One or two windows sit in the middle.** One window is centered at 40% width
instead of filling the screen. A second one joins it, also at 40%, and the pair
stays centered. At three or more, the columns go back to a third. A window you
resized by hand keeps its size until the window count crosses those steps.

![One window centered](media/one-centered.png)
![Two windows centered](media/two-centered.png)

**Desktops are stacked vertically.** Switching desktops slides up and down
(0.4 seconds) instead of changing instantly.

**Keys:**

| Keys | Action | Omarchy default it replaces |
|---|---|---|
| Super + R | Cycle the window's width: a third, half, full (not fullscreen) | none |
| Super + Up / Down | Previous / next desktop, empty ones included | Focus the window above / below |
| Super + Shift + Up / Down | Take the window to the previous / next desktop | Swap the window up / down |

Super+1…9, Super+Tab and the rest of Omarchy's keys work as before. On this
layout each window has the full height to itself, so the Up/Down window keys
rarely had anything to do.

## Install

Needs Omarchy with Hyprland's Lua config (`~/.config/hypr/hyprland.lua`).

```bash
git clone https://github.com/Farrooss/omarchy-ultrawide
cd omarchy-ultrawide
./install.sh
```

The installer:

- copies `hypr/ultrawide.lua` and `hypr/ultrawide-center.lua` into `~/.config/hypr/`
- adds two `require` lines to the end of `~/.config/hypr/hyprland.lua`, between
  `omarchy-ultrawide` marker comments, after saving a backup next to it
- reloads Hyprland and reports any config errors

It doesn't change any of your other files. Because it loads last, its settings
win over your `looknfeel.lua` and `bindings.lua`. Running it again just updates
the two files.

### Manual install

No script needed. Download the two files into `~/.config/hypr/`:

```bash
cd ~/.config/hypr
curl -O https://raw.githubusercontent.com/Farrooss/omarchy-ultrawide/main/hypr/ultrawide.lua
curl -O https://raw.githubusercontent.com/Farrooss/omarchy-ultrawide/main/hypr/ultrawide-center.lua
```

Then add these two lines to the end of `~/.config/hypr/hyprland.lua`:

```lua
require("hypr.ultrawide")
require("hypr.ultrawide-center")
```

Hyprland reloads when you save. To undo it, delete the two lines.

**Only want some of it?** Copy just those lines from `ultrawide.lua` into your
own `looknfeel.lua` or `bindings.lua`. For example, the `explicit_column_widths`
setting plus the `SUPER + R` line gives you width cycling and nothing else. The
centering of one or two windows is the only part that needs its own file
(`ultrawide-center.lua`, loaded with its `require` line).

## Change it

Edit `~/.config/hypr/ultrawide.lua`. Hyprland reloads when you save it.

- **Column width:** `column_width` (0.333 is a third).
- **Widths Super+R cycles through:** `explicit_column_widths`.
- **Gaps and border:** `gaps_in`, `gaps_out`, `border_size`.
- **Slide speed:** `speed` on the `workspaces` animation, in tenths of a second.
  Use `style = "slide"` for sideways.
- **Don't want a key?** Delete its line, and Omarchy's default comes back.

The centered widths for one and two windows are `SINGLE_WIDTH` and `PAIR_WIDTH`
at the top of `~/.config/hypr/ultrawide-center.lua`.

## Uninstall

```bash
./uninstall.sh
```

This takes the lines back out of `hyprland.lua`, deletes the two files and reloads
Hyprland, which gives you Omarchy's defaults again.

Installed by hand? Delete the two `require` lines, and the two files if you like.

## License

MIT
