-- Ambxst regenerates this file when its settings change.
local path = os.getenv("HOME") .. "/.local/share/ambxst/hyprland.lua"
local shell, err = loadfile(path)
if shell then
    shell()
else
    -- Keep the first session usable before Ambxst generates its config.
    print("Starting Ambxst to generate its config: " .. err)
    hl.on("hyprland.start", function()
        hl.exec_cmd("ambxst")
    end)
end

-- Personal overrides
hl.env("TERMINAL", "wezterm")
require("lua.binds")
require("lua.monitors")
require("lua.input")
