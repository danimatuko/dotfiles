------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Keep explicit outputs before the catch-all rule. Hyprland uses the first
-- matching monitor rule, so the fallback must come last.
hl.monitor({
	output = "eDP-1",
	mode = "2880x1800@120.0",
	position = "auto",
	scale = "1.5",
})

-- Apply preferred settings to any other output not listed above.
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})
