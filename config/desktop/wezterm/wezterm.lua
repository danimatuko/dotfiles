local wezterm = require("wezterm")
local path = wezterm.home_dir .. "/.cache/ambxst/ambxst.toml"
wezterm.add_to_config_reload_watch_list(path)
local ok, colors = pcall(wezterm.color.load_scheme, path)

return {
	font = wezterm.font("OpenMono Nerd"),
	font_size = 13.0,
	enable_tab_bar = false,
	colors = ok and colors or nil,
}
