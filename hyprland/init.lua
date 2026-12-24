local path = os.getenv("HOME") .. "/.config/personal-hypr/"
hl.env("TERMINAL", "wezterm")
local bind = dofile(path .. "binds.lua")
dofile(path .. "input.lua")
dofile(path .. "monitors.lua")
return bind
