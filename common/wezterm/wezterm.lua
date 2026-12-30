-- WezTerm configuration, mirroring the shared Kitty setup in
-- common/kitty/kitty.conf (and macos/kitty/kitty-macos.conf on macOS).
-- Single file for both platforms; macOS differences are selected below.
-- WezTerm loads this from $HOME/.wezterm.lua, which takes precedence over
-- the XDG location (${XDG_CONFIG_HOME:-$HOME/.config}/wezterm/wezterm.lua).

local wezterm = require("wezterm")
local config = wezterm.config_builder()

local is_macos = wezterm.target_triple:find("darwin", 1, true) ~= nil

-- Report the standard xterm-256color TERM instead of the wezterm-specific
-- one. Plain ssh to hosts without wezterm terminfo then works, with no
-- per-host install. See https://wezterm.org/config/lua/config/term.html
config.term = "xterm-256color"

-- Use the Mono variant, as in Kitty, so the family is exposed as monospaced.
-- Fall back to the non-Mono Nerd Font if the Mono faces are not installed.
config.font = wezterm.font_with_fallback({
	"JetBrainsMono Nerd Font Mono",
	"JetBrainsMono Nerd Font",
	"JetBrainsMono",
})
config.font_size = 15

-- Start at roughly the same 1000x600 pixel size as Kitty and Foot.
-- WezTerm measures the initial size in character cells, not pixels.
config.initial_cols = 120
config.initial_rows = 36

config.window_background_opacity = 0.90
config.window_padding = {
	left = 6,
	right = 6,
	top = 6,
	bottom = 4,
}

-- Window decorations
config.window_decorations = "INTEGRATED_BUTTONS|RESIZE"

config.default_cursor_style = "BlinkingBar"
config.cursor_blink_rate = 500
config.hide_mouse_cursor_when_typing = true

-- Zsh shell integration is automatic in current WezTerm versions
-- (there is no config flag for it), matching Kitty's shell_integration.

-- Match Kitty's default scrollback.
config.scrollback_lines = 10000
config.enable_scroll_bar = true

-- Tab bar at the top, shown only when two or more tabs are open, like
-- Kitty's tab_bar_min_tabs 2. WezTerm has no slanted powerline separators;
-- the fancy (native-style) tab bar is the closest equivalent.
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = false
-- Retro tab mode caps tabs at 16 glyphs by default, truncating titles.
-- Allow wider tabs (do not use 0: that sets every tab's width to 0 and
-- hides the tab bar entirely).
config.tab_max_width = 48

-- Use WezTerm's built-in Catppuccin Mocha scheme (the same theme Ghostty
-- uses), instead of hardcoding the palette. To switch themes, change this
-- one line; WezTerm ships 1000+ built-in schemes. The tab_bar override
-- below is the only manual color, kept so the active tab matches Kitty's
-- lavender active tab; config.colors takes precedence over color_scheme.
config.color_scheme = "Tokyo Night Moon"

-- config.colors = {
--   tab_bar = {
--     background = '#1e1e2e',
--     active_tab = { bg_color = '#b4befe', fg_color = '#1e1e2e' },
--     inactive_tab = { bg_color = '#313244', fg_color = '#a6adc8' },
--     inactive_tab_hover = { bg_color = '#45475a', fg_color = '#cdd6f4' },
--     new_tab = { bg_color = '#313244', fg_color = '#a6adc8' },
--     new_tab_hover = { bg_color = '#45475a', fg_color = '#cdd6f4' },
--   },
-- }

-- Key bindings, mirroring Kitty's shared and macOS-specific mappings.
-- Ctrl+Shift+T always opens a local tab in the home directory, even from
-- an SSH pane. Plain SpawnTab would inherit the current pane's working
-- directory, reconnecting to the remote host; SpawnCommandInNewTab with
-- the default (local) domain and an explicit cwd avoids that. Kitty uses
-- --cwd=root (the window's starting directory); home is the local
-- directory available here.
local keys = {
	{
		key = "t",
		mods = "CTRL|SHIFT",
		action = wezterm.action.SpawnCommandInNewTab({
			domain = "DefaultDomain",
			cwd = os.getenv("HOME"),
		}),
	},
	{
		key = "w",
		mods = "CTRL|SHIFT",
		action = wezterm.action.CloseCurrentTab({ confirm = false }),
	},
	{ key = "Tab", mods = "CTRL", action = wezterm.action.ActivateTabRelative(1) },
	{ key = "Tab", mods = "CTRL|SHIFT", action = wezterm.action.ActivateTabRelative(-1) },
	{ key = "RightArrow", mods = "CTRL|SHIFT", action = wezterm.action.ActivateTabRelative(1) },
	{ key = "LeftArrow", mods = "CTRL|SHIFT", action = wezterm.action.ActivateTabRelative(-1) },
	{ key = "PageDown", mods = "CTRL", action = wezterm.action.ActivateTabRelative(1) },
	{ key = "PageUp", mods = "CTRL", action = wezterm.action.ActivateTabRelative(-1) },
	{ key = "PageDown", mods = "CTRL|SHIFT", action = wezterm.action.MoveTabRelative(1) },
	{ key = "PageUp", mods = "CTRL|SHIFT", action = wezterm.action.MoveTabRelative(-1) },
	-- Move the current tab left/right (WezTerm has no drag-to-reorder).
	{ key = "RightArrow", mods = "ALT|SHIFT", action = wezterm.action.MoveTabRelative(1) },
	{ key = "LeftArrow", mods = "ALT|SHIFT", action = wezterm.action.MoveTabRelative(-1) },
	{ key = "n", mods = "CTRL|SHIFT", action = wezterm.action.SpawnWindow },
	{ key = "c", mods = "CTRL|SHIFT", action = wezterm.action.CopyTo("Clipboard") },
	{ key = "v", mods = "CTRL|SHIFT", action = wezterm.action.PasteFrom("Clipboard") },
	{ key = "=", mods = "CTRL", action = wezterm.action.IncreaseFontSize },
	{ key = "+", mods = "CTRL|SHIFT", action = wezterm.action.IncreaseFontSize },
	{ key = "-", mods = "CTRL", action = wezterm.action.DecreaseFontSize },
	{ key = "0", mods = "CTRL", action = wezterm.action.ResetFontSize },
	{ key = "Enter", mods = "CTRL", action = wezterm.action.ToggleFullScreen },
	{ key = ",", mods = "CTRL|SHIFT", action = wezterm.action.ReloadConfiguration },
}

-- Line-editing shortcuts send Ctrl+A / Ctrl+E, as in Kitty. On macOS use
-- Command, otherwise Alt, matching the Kitty macOS override.
local line_mods = is_macos and "CMD" or "ALT"
table.insert(keys, {
	key = "LeftArrow",
	mods = line_mods,
	action = wezterm.action.SendKey({ key = "a", mods = "CTRL" }),
})
table.insert(keys, {
	key = "RightArrow",
	mods = line_mods,
	action = wezterm.action.SendKey({ key = "e", mods = "CTRL" }),
})

-- Numbered tab shortcuts. On macOS use Command+1..9 (tab 9, as in
-- kitty-macos.conf); otherwise Alt+1..8 plus Alt+9 for the last tab
-- (ActivateTab accepts -1 for the right-most tab).
for i = 1, 8 do
	table.insert(keys, {
		key = tostring(i),
		mods = is_macos and "CMD" or "ALT",
		action = wezterm.action.ActivateTab(i - 1),
	})
end
table.insert(keys, {
	key = "9",
	mods = is_macos and "CMD" or "ALT",
	action = is_macos and wezterm.action.ActivateTab(8) or wezterm.action.ActivateTab(-1),
})

-- Native macOS copy/paste. These are also WezTerm defaults; pinned here
-- explicitly so they do not depend on upstream defaults.
if is_macos then
	table.insert(keys, { key = "c", mods = "CMD", action = wezterm.action.CopyTo("Clipboard") })
	table.insert(keys, { key = "v", mods = "CMD", action = wezterm.action.PasteFrom("Clipboard") })
end

config.keys = keys

-- Optional local overrides, not tracked in git (the equivalent of a
-- machine-specific kitty-*.conf include). If $HOME/.wezterm.local.lua
-- exists, its returned table is applied last, replacing config values
-- wholesale (including nested tables such as colors or keys). Example:
--
--   return {
--     font_size = 16,
--     color_scheme = 'Catppuccin Mocha',
--   }
local local_config_path = (os.getenv("HOME") or "") .. "/.wezterm.local.lua"
local local_file = io.open(local_config_path, "r")
if local_file then
	local_file:close()
	local ok, overrides = pcall(dofile, local_config_path)
	if ok and type(overrides) == "table" then
		for key, value in pairs(overrides) do
			config[key] = value
		end
	end
end

return config
