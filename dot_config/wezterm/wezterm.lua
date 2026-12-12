local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

config.term = 'wezterm'
config.enable_kitty_keyboard = true

config.font = wezterm.font 'FiraCode Nerd Font'
config.font_size = 18

config.colors = {
  foreground = '#dddddd',
  background = '#000000',
  tab_bar = {
    background = '#000000',
    active_tab = { bg_color = '#dddddd', fg_color = '#000000' },
    inactive_tab = { bg_color = '#222222', fg_color = '#dddddd' },
    inactive_tab_hover = { bg_color = '#333333', fg_color = '#dddddd' },
    new_tab = { bg_color = '#000000', fg_color = '#dddddd' },
    new_tab_hover = { bg_color = '#222222', fg_color = '#ffffff' },
  },
}
config.window_background_opacity = 0.8
config.wayland_window_background_blur = true
config.macos_window_background_blur = 1
config.win32_system_backdrop = 'Acrylic'

config.scrollback_lines = 10000

config.cursor_blink_rate = 0

if not wezterm.target_triple:find 'windows' then
  config.default_prog = { 'zsh', '-l' }
end

config.tab_bar_at_bottom = true
config.hide_tab_bar_if_only_one_tab = false
config.use_fancy_tab_bar = false

local tab_max_width = 20
config.tab_max_width = tab_max_width

config.underline_thickness = '5px'

local ACTIVE = '#dddddd'
local INACTIVE = '#222222'
local HOVER = '#333333'
local EDGE =  '#000000'
local SLANT = utf8.char(0xe0bc)

wezterm.on('format-tab-title', function(tab, tabs, _, _, hover, max_width)
  local title = tab.tab_title
  if #title == 0 then
    title = tab.active_pane.title
  end

  local bg = tab.is_active and ACTIVE or (hover and HOVER or INACTIVE)
  local fg = tab.is_active and '#000000' or '#dddddd'

  local next_tab = tabs[tab.tab_index + 2]
  local next_bg = next_tab and (next_tab.is_active and ACTIVE or INACTIVE) or EDGE
  local same_bg = next_bg == bg

  local sep = same_bg and '╱' or SLANT
  local sep_bg = same_bg and bg or next_bg
  local sep_fg = same_bg and EDGE or bg

  return {
    { Background = { Color = bg } },
    { Foreground = { Color = fg } },
    { Text = wezterm.truncate_right(' ' .. title .. ' ', max_width - 1) },
    { Background = { Color = sep_bg } },
    { Foreground = { Color = sep_fg } },
    { Text = sep },
  }
end)

config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1000 }

local function sh_quote(s)
  return "'" .. s:gsub("'", "'\\''") .. "'"
end

local function open_scrollback(window, pane)
  local dims = pane:get_dimensions()
  local text = pane:get_lines_as_escapes(dims.scrollback_rows + dims.viewport_rows)
  local name = os.tmpname()
  local file = io.open(name, 'w+')

  if not file then
    return
  end

  file:write(text)
  file:flush()
  file:close()

  local cmd = string.format(
    'nvim -c %s -- %s; rc=$?; rm -f %s; exit "$rc"',
    sh_quote 'luafile ~/.config/kitty/scrollback.lua',
    sh_quote(name),
    sh_quote(name))

  local cwd_url = pane:get_current_working_dir()
  window:perform_action(act.SpawnCommandInNewTab {
    args = { 'zsh', '-lic', cmd },
    cwd = cwd_url and cwd_url.file_path or nil,
  }, pane)
end

local function move_to_new_window(window, pane)
  local count = 0

  for _, tab in ipairs(window:mux_window():tabs()) do
    count = count + #tab:panes()
  end

  if count < 2 then
    window:toast_notification('WezTerm', 'This window has only one pane', nil, 3000)
    return
  end

  window:perform_action(act.PaneSelect { mode = 'MoveToNewWindow' }, pane)
end

config.keys = {
  { key = 'a', mods = 'LEADER|CTRL',  action = act.SendKey { key = 'a', mods = 'CTRL' } },

  { key = '<',  mods = 'CTRL|SHIFT', action = act.MoveTabRelative(-1) },
  { key = '>', mods = 'CTRL|SHIFT', action = act.MoveTabRelative(1) },

  { key = 'q', mods = 'CTRL|SHIFT',   action = act.CloseCurrentTab { confirm = false } },

  { key = '-', mods = 'LEADER',       action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = '|', mods = 'LEADER|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },

  { key = 'h', mods = 'LEADER',       action = act.ActivatePaneDirection 'Left' },
  { key = 'j', mods = 'LEADER',       action = act.ActivatePaneDirection 'Down' },
  { key = 'k', mods = 'LEADER',       action = act.ActivatePaneDirection 'Up' },
  { key = 'l', mods = 'LEADER',       action = act.ActivatePaneDirection 'Right' },
  { key = 'r', mods = 'LEADER',       action = act.ActivateKeyTable { name = 'resize_pane', one_shot = false, prevent_fallback = true, }, },
  { key = 'w', mods = 'CTRL',         action = wezterm.action.CloseCurrentPane { confirm = true }, },

  { key = 'y', mods = 'LEADER',       action = wezterm.action_callback(open_scrollback) },
  { key = 'm', mods = 'CTRL|ALT',     action = wezterm.action_callback(move_to_new_window), },
}

config.key_tables = {
  resize_pane = {
    { key = 'LeftArrow',  action = act.AdjustPaneSize { 'Left', 2 } },
    { key = 'RightArrow', action = act.AdjustPaneSize { 'Right', 2 } },
    { key = 'UpArrow',    action = act.AdjustPaneSize { 'Up', 2 } },
    { key = 'DownArrow',  action = act.AdjustPaneSize { 'Down', 2 } },
    { key = 'Escape',     action = 'PopKeyTable' },
    { key = 'c',          mods = 'CTRL',                             action = 'PopKeyTable' },
  },
}

return config
