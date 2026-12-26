local wezterm = require("wezterm")
local path = os.getenv("WEZTERM_THEME_FILE")
local colors
if path then
	wezterm.add_to_config_reload_watch_list(path)
	local ok, scheme = pcall(wezterm.color.load_scheme, path)
	if ok then colors = scheme end
end

return {
	font = wezterm.font("OpenMono Nerd"),
	font_size = 13.0,
	window_background_opacity = 0.95,
	enable_tab_bar = false,
	colors = colors,
}
