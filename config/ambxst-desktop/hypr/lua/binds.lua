-- Load after Ambxst. Replace only the combinations we use.
local function bind(keys, action, options)
    hl.unbind(keys)
    hl.bind(keys, action, options or {})
end

local function super(keys, action)
    bind("SUPER + " .. keys, action)
end

local exec = hl.dsp.exec_cmd
local window = hl.dsp.window
super("RETURN", exec("wezterm"))
super("O", exec("obsidian"))
super("E", exec("dolphin"))
super("B", exec("vivaldi"))
super("Q", window.close())
super("T", window.float({ action = "toggle" }))
super("F", window.fullscreen({ action = "toggle" }))
super("M", window.fullscreen({ mode = "maximized", action = "toggle" }))
super("SHIFT + X", hl.dsp.exit())
super("SHIFT + R", exec("hyprctl reload"))

super("A", exec("ambxst run launcher"))
super("N", exec("ambxst run dashboard"))
super("V", exec("ambxst run clipboard"))
super("S", exec("ambxst run screenshot"))
super("ESCAPE", exec("ambxst lock"))
super("SHIFT + ESCAPE", exec("ambxst run powermenu"))
super("SHIFT + A", exec("ambxst reload"))
super("SHIFT + T", exec("ambxst run config"))
super("SHIFT + W", exec("ambxst run wallpapers"))

-- Master layout navigation
hl.config({ general = { layout = "master" } })
super("P", hl.dsp.layout("swapwithmaster auto"))
super("D", hl.dsp.layout("orientationnext"))
super("COMMA", hl.dsp.layout("focusmaster auto"))
super("PERIOD", hl.dsp.layout("cyclenext"))
super("SHIFT + PERIOD", hl.dsp.layout("cycleprev"))

for _, row in ipairs({
    { "h", "Left", "swapprev", "-1" },
    { "l", "Right", "swapnext", "+1" },
    { "k", "Up", "swapwithmaster auto" },
    { "j", "Down", "swapnext" },
}) do
    local letter, arrow, swap, workspace = table.unpack(row)
    for _, key in ipairs({ letter, arrow }) do
        super(key, hl.dsp.focus({ direction = arrow:lower() }))
        super("ALT + " .. key, hl.dsp.layout(swap))
        if workspace then
            super("CTRL + " .. key, hl.dsp.focus({ workspace = workspace }))
            super("CTRL + SHIFT + " .. key, window.move({ workspace = workspace }))
        end
    end
end

for i = 1, 10 do
    local key = tostring(i % 10)
    super(key, hl.dsp.focus({ workspace = i }))
    super("SHIFT + " .. key, window.move({ workspace = i }))
end
super("mouse_down", hl.dsp.focus({ workspace = "e+1" }))
super("mouse_up", hl.dsp.focus({ workspace = "e-1" }))
bind("SUPER + mouse:272", window.drag(), { mouse = true })
bind("SUPER + mouse:273", window.resize(), { mouse = true })

-- Ambxst handles screen brightness and speaker mute.
local repeatable = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume", exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), repeatable)
bind("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), repeatable)
bind("XF86AudioMicMute", exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
bind("XF86AudioPlay", exec("playerctl play-pause"), { locked = true })
bind("XF86AudioPrev", exec("playerctl previous"), { locked = true })
bind("XF86AudioNext", exec("playerctl next"), { locked = true })
bind("XF86WLAN", exec([[sh -c 'if [ "$(LC_ALL=C nmcli radio wifi)" = enabled ]; then nmcli radio wifi off; else nmcli radio wifi on; fi']]), { locked = true })
bind("XF86Refresh", exec("wtype -k F5"))
