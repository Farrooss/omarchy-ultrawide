-- omarchy-ultrawide: one or two windows sit in the middle of the screen at 40%
-- width each; with three or more, every column goes back to a third.
--
-- Columns are only resized when a desktop crosses between one, two and three
-- or more windows, so a column resized by hand is left alone until then.

local SINGLE_WIDTH = 0.4
local PAIR_WIDTH = 0.4
local DEFAULT_WIDTH = 0.333

local applied = {}

local function tiled_windows(workspace)
  local list = {}
  for _, window in ipairs(hl.get_workspace_windows(workspace.id)) do
    if window.mapped and not window.hidden and not window.floating then
      list[#list + 1] = window
    end
  end
  return list
end

local function column_count(windows)
  local xs, count = {}, 0
  for _, window in ipairs(windows) do
    if not xs[window.at.x] then
      xs[window.at.x] = true
      count = count + 1
    end
  end
  return count
end

-- Slide the view so the columns start where they should: centered for one
-- column, at the left edge of the screen for several.
local function place(workspace, centered)
  local windows = tiled_windows(workspace)
  if #windows == 0 then
    return
  end
  local monitor = hl.get_active_monitor()
  local border = hl.get_config("general.border_size") or 0
  local min_x, max_right
  for _, window in ipairs(windows) do
    local x, right = window.at.x, window.at.x + window.size.x
    min_x = min_x and math.min(min_x, x) or x
    max_right = max_right and math.max(max_right, right) or right
  end

  local target = monitor.x + border
  if centered then
    local screen = monitor.width / monitor.scale
    target = monitor.x + math.floor((screen - (max_right - min_x)) / 2)
  end
  local shift = math.floor(target - min_x)
  if shift ~= 0 then
    -- "layout move" focuses the column it scrolls to; keep the window that had focus.
    local focused = hl.get_active_window()
    hl.dispatch(hl.dsp.layout("move " .. shift))
    if focused and hl.get_window("address:" .. focused.address) then
      hl.dispatch(hl.dsp.focus({ window = "address:" .. focused.address }))
    end
  end
end

local function sync()
  local workspace = hl.get_active_workspace()
  if not workspace or workspace.tiled_layout ~= "scrolling" then
    return
  end

  local columns = column_count(tiled_windows(workspace))
  local single = columns == 1
  local width = single and SINGLE_WIDTH or (columns == 2 and PAIR_WIDTH or DEFAULT_WIDTH)
  -- Cache on column count: 1 and 2 columns share a width but still need a resize and re-place.
  local key = math.min(columns, 3)
  if applied[workspace.id] == key then
    return
  end

  applied[workspace.id] = key
  hl.dispatch(hl.dsp.layout("colresize all " .. width))
  hl.timer(function() place(workspace, single) end, { type = "oneshot", timeout = 50 })
end

-- Let the layout settle (a closing window is still listed when its event fires).
local function later()
  hl.timer(sync, { type = "oneshot", timeout = 50 })
end

hl.on("window.open", later)
hl.on("window.destroy", later)
hl.on("window.move_to_workspace", later)
hl.on("window.active", later)
hl.on("config.reloaded", function()
  applied = {}
  later()
end)
