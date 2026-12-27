-- Run from the repository root with lua tests/monitors.lua.
-- Simulate the display list and lid sensor without touching the live session.
local outputs, lid, disabled, wake
local binds, events, timers = {}, {}, {}
local hl = {
	get_monitors = function() return outputs end,
	get_monitor = function(name)
		for _, monitor in ipairs(outputs) do
			if monitor.name == name then return monitor end
		end
	end,
	monitor = function(rule)
		if rule.output == "eDP-1" then disabled = rule.disabled end
	end,
	unbind = function() end,
	bind = function(key, callback, options)
		assert(options.locked)
		binds[key] = callback
	end,
	on = function(event, callback) events[event] = callback end,
	timer = function(callback, options)
		assert(options.type == "oneshot")
		table.insert(timers, { callback = callback, timeout = options.timeout })
	end,
	dsp = { dpms = function(args) return args end },
	dispatch = function(args) wake = args end,
}
local function reload()
	timers = {}
	local io = { open = function()
		if lid then
			return { read = function() return "state: " .. lid end, close = function() end }
		end
	end }
	disabled = nil
	assert(loadfile("config/hypr/monitors.lua", "t", { hl = hl, io = io, ipairs = ipairs }))()
end

local function settle()
	local pending = timers
	timers = {}
	for _, timer in ipairs(pending) do timer.callback() end
end

local function screen(name, backend)
	return { name = name, hardware_details = { backend = backend }, enabled = true, dpms_status = true }
end
local panel = screen("eDP-1", "drm")
local external = screen("DP-1", "drm")
local fallback = screen("FALLBACK", "headless")
outputs, lid = { panel, external }, "open"
reload()
assert(disabled == false)
lid = "closed"
binds["switch:on:Lid Switch"]()
assert(disabled)
outputs = { external }
reload()
assert(disabled, "reload must preserve closed-lid mode")

-- Unplug before opening the lid. The old output may still appear mid-event.
events["monitor.removed"](external)
outputs = { fallback }
settle()
assert(disabled == false, "FALLBACK must never keep the laptop screen disabled")
outputs = { panel }
panel.dpms_status = false
settle()
assert(wake.monitor == panel.name and wake.action == "on")
panel.dpms_status, wake = true, nil
outputs = { panel, screen("HEADLESS-2", "headless") }
reload()
assert(disabled == false, "virtual displays do not count as an external screen")
outputs = { panel, external }
events["monitor.added"](external)
settle()
assert(disabled, "reconnecting while closed should restore docked mode")
lid = "open"
binds["switch:off:Lid Switch"]()
settle()
assert(disabled == false and not wake, "do not toggle an already powered panel")

-- After suspend the panel can be black even when DPMS reports it as on.
binds["SUPER + CTRL + F12"]()
settle()
assert(wake and wake.monitor == panel.name and wake.action == "off", "manual recovery should cycle eDP-1")
assert(#timers == 1 and timers[1].timeout >= 1000, "leave the panel off for at least a second")
settle()
assert(wake.monitor == panel.name and wake.action == "on", "always finish the cycle by waking eDP-1")
wake = nil

lid = "closed"
for _, field in ipairs({ "enabled", "dpms_status", "is_mirror" }) do
	external[field] = field == "is_mirror"
	reload()
	assert(disabled == false, field)
	external[field] = field ~= "is_mirror"
end
reload()
assert(disabled)
binds["SUPER + CTRL + F12"]()
events["monitor.added"](panel)
panel.dpms_status = false
settle()
assert(disabled == false and wake.monitor == panel.name and wake.action == "on")
lid = nil
reload()
assert(disabled == false, "missing lid state should leave the panel enabled")
print("Monitor checks passed")
