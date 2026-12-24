-- Loaded after Hyprconf's own settings and bindings.
hl.env("TERMINAL", "wezterm")
local scripts = os.getenv("HOME") .. "/.hyprconf/hypr/scripts/sh/qs-"
local bind = require("lua.binds")
bind({
    A = scripts .. "launcher.sh",
    N = scripts .. "settings.sh",
    V = scripts .. "clipboard.sh",
    S = scripts .. "screenshot.sh",
    ESCAPE = scripts .. "lock.sh",
    ["SHIFT + ESCAPE"] = scripts .. "power.sh",
    ["SHIFT + A"] = scripts .. "reload.sh",
    ["SHIFT + T"] = scripts .. "settings.sh",
    ["SHIFT + W"] = scripts .. "wallpaper.sh",
})
require("lua.input")
