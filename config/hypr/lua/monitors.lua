------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Keep explicit outputs before the catch-all rule. Hyprland uses the first
-- matching monitor rule, so the fallback must come last.
hl.monitor({
	output = "eDP-1",
	mode = "2880x1800@120.0",
	position = "4480x0",
	scale = "1.5",
})

hl.monitor({
	output = "DP-1",
	mode = "2560x1080@59.98",
	position = "1920x0",
	scale = "1.0",
})

-- Apply preferred settings to any other output not listed above.
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})
