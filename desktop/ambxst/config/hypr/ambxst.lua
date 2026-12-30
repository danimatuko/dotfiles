local home = os.getenv("HOME")

-- Load Ambxst's generated settings first.
local shell, err = loadfile(home .. "/.local/share/ambxst/hyprland.lua")
if shell then
    shell()
else
    -- Keep the first session usable before Ambxst generates its config.
    print("Starting Ambxst to generate its config: " .. err)
    hl.on("hyprland.start", function()
        hl.exec_cmd("ambxst")
    end)
end

hl.env("WEZTERM_THEME_FILE", home .. "/.cache/ambxst/ambxst.toml")
hl.env("NVIM_THEME_FILE", home .. "/.cache/ambxst/colors.json")

-- Replace Ambxst defaults for these keys.
for keys, command in pairs({
    ["SUPER + A"] = "ambxst run launcher",
    ["SUPER + N"] = "ambxst run dashboard",
    ["SUPER + V"] = "ambxst run clipboard",
    ["SUPER + S"] = "ambxst run screenshot",
    ["SUPER + ESCAPE"] = "ambxst lock",
    ["SUPER + SHIFT + ESCAPE"] = "ambxst run powermenu",
    ["SUPER + SHIFT + A"] = "ambxst reload",
    ["SUPER + SHIFT + T"] = "ambxst run config",
    ["SUPER + SHIFT + W"] = "ambxst run wallpapers",
    ["SUPER + ALT + A"] = "ambxst run assistant",
    ["SUPER + ALT + PERIOD"] = "ambxst run emoji",
    ["SUPER + ALT + N"] = "ambxst run notes",
    ["SUPER + ALT + T"] = "ambxst run tmux",
    ["SUPER + ALT + S"] = "ambxst run tools",
    ["SUPER + ALT + R"] = "ambxst run screenrecord",
    ["SUPER + ALT + G"] = "ambxst run lens",
}) do
    hl.unbind(keys)
    hl.bind(keys, hl.dsp.exec_cmd(command))
end

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
