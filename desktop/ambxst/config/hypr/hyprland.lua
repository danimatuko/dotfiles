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
hl.env("WEZTERM_THEME_FILE", os.getenv("HOME") .. "/.cache/ambxst/ambxst.toml")
local bind = dofile(os.getenv("HOME") .. "/.config/personal-hypr/init.lua")
bind({
    A = "ambxst run launcher",
    N = "ambxst run dashboard",
    V = "ambxst run clipboard",
    S = "ambxst run screenshot",
    ESCAPE = "ambxst lock",
    ["SHIFT + ESCAPE"] = "ambxst run powermenu",
    ["SHIFT + A"] = "ambxst reload",
    ["SHIFT + T"] = "ambxst run config",
    ["SHIFT + W"] = "ambxst run wallpapers",
})
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
