-- omarchy-ultrawide: settings and keys for a 32:9 super-ultrawide monitor.
-- Loaded from ~/.config/hypr/hyprland.lua after your own looknfeel and bindings,
-- so it wins over them. Change anything here, or delete a block to keep Omarchy's.

-- Side-scrolling layout: each window is a column a third of the screen wide.
-- Three sit side by side; a fourth scrolls in from the edge.
hl.config({
  general = {
    gaps_in = 0,
    gaps_out = 0,
    border_size = 1,
    layout = "scrolling",
  },
  scrolling = {
    column_width = 0.333,
    -- The widths SUPER+R cycles through: a third, half, full width.
    explicit_column_widths = "0.333, 0.5, 1.0",
    -- A lone window doesn't fill the screen; ultrawide-center.lua centers it.
    fullscreen_on_one_column = false,
  },
})

-- No border when a desktop has only one visible tiled window.
o.window({ workspace = "w[tv1]", float = false }, { border_size = 0 })

-- Desktops are stacked vertically: switching slides up and down.
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slidevert" })

-- SUPER+UP/DOWN: previous/next desktop (Omarchy: focus the window above/below).
o.rebind("SUPER + UP", "Previous workspace", hl.dsp.focus({ workspace = "r-1" }))
o.rebind("SUPER + DOWN", "Next workspace", hl.dsp.focus({ workspace = "r+1" }))
-- SUPER+SHIFT+UP/DOWN: take the window to the previous/next desktop (Omarchy: swap up/down).
o.rebind("SUPER + SHIFT + UP", "Move window to previous workspace", hl.dsp.window.move({ workspace = "r-1" }))
o.rebind("SUPER + SHIFT + DOWN", "Move window to next workspace", hl.dsp.window.move({ workspace = "r+1" }))

-- SUPER+R: cycle the window's width through a third, half and full (not fullscreen).
o.rebind("SUPER + R", "Cycle window width", hl.dsp.layout("colresize +conf"))
