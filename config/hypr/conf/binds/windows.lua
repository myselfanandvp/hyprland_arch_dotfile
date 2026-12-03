--    ╭────────────────────────────╮
--      WINDOWS, GROUPS, MOUSE
--    ╰────────────────────────────╯

local vars = require("conf.vars")
local lib = require("conf.lib")
local mod = lib.mod
local exec = lib.exec
local active_layout = lib.active_layout
local bind_all = lib.bind_all

local DIRS = {
	H = { name = "left", scroll = "focus l", group = "l" },
	J = { name = "down", scroll = "focus r", group = "d" },
	K = { name = "up", scroll = "focus l", group = "u" },
	L = { name = "right", scroll = "focus r", group = "r" },
}

local function focus_dir(dir_name, scroll_cmd)
	if active_layout() == "scrolling" and scroll_cmd then
		hl.dispatch(hl.dsp.layout(scroll_cmd))
	else
		hl.dispatch(hl.dsp.focus({ direction = dir_name }))
	end
end

for key, info in pairs(DIRS) do
	bind_all({
		{
			mod(key),
			function()
				focus_dir(info.name, (key == "H" or key == "L") and info.scroll or nil)
			end,
		},
		{
			mod("SHIFT + " .. key),
			hl.dsp.window.move({ direction = info.name }),
		},
		{
			mod("CTRL + " .. key),
			hl.dsp.window.move({ into_group = info.group }),
		},
	})
end

local RESIZES = {
	{ mod("SHIFT + LEFT"), "-20 0" },
	{ mod("SHIFT + RIGHT"), "20 0" },
	{ mod("SHIFT + UP"), "0 -20" },
	{ mod("SHIFT + DOWN"), "0 20" },
}

for _, r in ipairs(RESIZES) do
	hl.bind(r[1], exec("hyprctl dispatch resizeactive " .. r[2]))
end

local function resize_active_window(direction)
	local layout = active_layout()
	local delta = direction * 0.05
	local window = hl.get_active_window()

	if window and window.floating then
		hl.dispatch(exec("hyprctl dispatch resizeactive " .. (direction > 0 and "40 0" or "-40 0")))
	elseif layout == "scrolling" then
		hl.dispatch(hl.dsp.layout("colresize " .. (delta > 0 and "+" or "") .. delta))
	elseif layout == "master" then
		hl.dispatch(hl.dsp.layout("mfact " .. (delta > 0 and "+" or "") .. delta))
	elseif layout == "dwindle" then
		hl.dispatch(hl.dsp.layout("splitratio " .. (delta > 0 and "+" or "") .. delta))
	else
		-- Keep the bindings useful for layouts without a layout-specific resize message.
		hl.dispatch(exec("hyprctl dispatch resizeactive " .. (direction > 0 and "40 0" or "-40 0")))
	end
end

local function reset_active_window_size()
	local layout = active_layout()
	local window = hl.get_active_window()

	if window and window.floating then
		hl.dispatch(exec("hyprctl dispatch resizeactive exact 50% 50%"))
	elseif layout == "scrolling" then
		hl.dispatch(hl.dsp.layout("colresize 0.5"))
	elseif layout == "master" then
		hl.dispatch(hl.dsp.layout("mfact exact 0.5"))
	elseif layout == "dwindle" then
		hl.dispatch(hl.dsp.layout("splitratio 1.0 exact"))
	else
		hl.dispatch(exec("hyprctl dispatch resizeactive exact 50% 50%"))
	end
end

bind_all({
	{
		mod("bracketleft"),
		function()
			resize_active_window(1)
		end,
	},
	{
		mod("bracketright"),
		function()
			resize_active_window(-1)
		end,
	},
	{ mod("R"), reset_active_window_size },
})

bind_all({
	{ mod("Q"), hl.dsp.window.close() },
	{ mod("V"), hl.dsp.window.float({ action = "toggle" }) },
	{ mod("F"), hl.dsp.window.fullscreen({ mode = 1 }) },
	{ mod("M"), hl.dsp.window.fullscreen({ mode = 0 }) },
	{ mod("TAB"), hl.dsp.focus({ workspace = "previous" }) },

	-- Layout-aware actions
	{
		mod("A"),
		function()
			if active_layout() == "dwindle" then
				hl.dispatch(hl.dsp.layout("togglesplit"))
			end
		end,
	},
	{
		mod("C"),
		function()
			if active_layout() == "scrolling" then
				hl.dispatch(hl.dsp.layout("center"))
			else
				hl.dispatch(exec(vars.apps.editor))
			end
		end,
	},
	{
		mod("mouse_up"),
		function()
			if active_layout() == "scrolling" then
				hl.dispatch(hl.dsp.layout("focus l"))
			else
				hl.dispatch(hl.dsp.focus({ direction = "up" }))
			end
		end,
	},
	{
		mod("mouse_down"),
		function()
			if active_layout() == "scrolling" then
				hl.dispatch(hl.dsp.layout("focus r"))
			else
				hl.dispatch(hl.dsp.focus({ direction = "down" }))
			end
		end,
	},
})

bind_all({
	{ mod("G"), hl.dsp.group.toggle() },
	{ mod("CTRL + G"), hl.dsp.window.move({ out_of_group = true }) },
	{ mod("ALT + TAB"), hl.dsp.group.next() },
	{ mod("ALT + SHIFT + TAB"), hl.dsp.group.prev() },
})

bind_all({
	{ mod("mouse:272"), hl.dsp.window.drag(), { mouse = true } },
	{
		mod("mouse:273"),
		hl.dsp.window.fullscreen({ mode = 1, action = "toggle" }),
		{ mouse = true },
	},
})
