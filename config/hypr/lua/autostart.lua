---------------------
---- AUTOSTART ----
---------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function()
	-- hyprpm loads enabled plugins into each new Hyprland process.
	hl.exec_cmd("sh -c 'command -v hyprpm >/dev/null 2>&1 && hyprpm reload >/tmp/hyprpm-reload.log 2>&1'")
	hl.exec_cmd("qs -c noctalia-shell")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("hyprsunset")
	hl.exec_cmd("cliphist daemon")
	hl.exec_cmd("wl-paste --watch cliphist store")
	hl.exec_cmd("udiskie --notify")
	hl.exec_cmd("canberra-gtk-play -i desktop-login")
end)
