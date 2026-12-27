------------------
---- MONITORS ----
------------------

-- https://wiki.hypr.land/0.57.0/configuring/core/monitors/
-- Keep explicit outputs before the catch-all rule. Hyprland uses the first
-- matching monitor rule, so the fallback must come last.
local panel = {
	output = "eDP-1",
	mode = "2880x1800@120.0",
	position = "auto",
	scale = "1.5",
}

local function has_external()
	for _, monitor in ipairs(hl.get_monitors()) do
		-- Hyprland creates a virtual FALLBACK output when the last screen goes away.
		if
				monitor.name ~= panel.output
				and monitor.name ~= "FALLBACK"
				and monitor.enabled
				and monitor.dpms_status
				and not monitor.is_mirror
		then
			local hardware = monitor.hardware_details
			if hardware and hardware.backend == "drm" then
				return true
			end
		end
	end
	return false
end

local function lid_closed()
	local state = io.open("/proc/acpi/button/lid/LID0/state")
	if not state then
		return false
	end
	local line = state:read("*l")
	state:close()
	return line ~= nil and line:match("closed") ~= nil
end

local force_panel = false
local function wake_panel()
	if not panel.disabled then
		hl.dispatch(hl.dsp.dpms({ monitor = panel.output, action = "on" }))
	end
end

local function restore_panel(cycle)
	panel.disabled = false
	hl.monitor(panel)
	-- Wake the panel after it rejoins the layout, including after suspend.
	hl.timer(function()
		local monitor = hl.get_monitor(panel.output)
		if panel.disabled or not monitor or not monitor.enabled then return end
		if not monitor.dpms_status then
			wake_panel()
		elseif cycle then
			-- After suspend DPMS can report "on" while the panel is black.
			hl.dispatch(hl.dsp.dpms({ monitor = panel.output, action = "off" }))
			hl.timer(wake_panel, { timeout = 1200, type = "oneshot" })
		end
	end, { timeout = 500, type = "oneshot" })
end

local function configure_panel(closed)
	local disable = not force_panel and closed and has_external()
	-- Changing the panel itself can generate another monitor event.
	if panel.disabled and not disable then
		restore_panel()
	elseif panel.disabled ~= disable then
		panel.disabled = disable
		hl.monitor(panel)
	end
end

-- A config reload does not replay the physical switch event.
configure_panel(lid_closed())

-- Apply preferred settings to any other output not listed above.
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})

-- Replace display power bindings only; keep the session lock binding.
local switch = { locked = true, ignore_mods = true, submap_universal = true }
local close = "switch:on:Lid Switch"
local open = "switch:off:Lid Switch"
hl.unbind(close)
hl.unbind(open)

-- Disabling the output lets Hyprland migrate its workspaces; DPMS does not.
hl.bind(close, function()
	force_panel = false
	configure_panel(true)
end, switch)

hl.bind(open, function() restore_panel() end, switch)

-- A dock can disappear without a lid event. Read the current outputs after
-- Hyprland finishes the change, including when unplug and lid-open overlap.
local function hotplug()
	hl.timer(function()
		configure_panel(lid_closed())
	end, { timeout = 150, type = "oneshot" })
end
hl.on("monitor.removed", hotplug)
hl.on("monitor.added", hotplug)

-- Manual recovery even if the lid sensor or display detection gets stuck.
hl.bind("SUPER + CTRL + F12", function()
	force_panel = true
	restore_panel(true)
end, { locked = true, submap_universal = true })
