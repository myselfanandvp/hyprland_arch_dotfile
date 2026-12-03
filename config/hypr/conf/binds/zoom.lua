--    ╭────────────────────────────╮
--      CURSOR ZOOM
--    ╰────────────────────────────╯

local lib = require("conf.lib")
local mod = lib.mod
local bind_all = lib.bind_all

local ZOOM_STEP = 0.8
local ZOOM_MIN = 1.0

local function set_zoom(value)
	hl.config({
		cursor = {
			zoom_factor = value,
		},
	})
end

local function adjust_zoom(offset)
	local current = hl.get_config("cursor.zoom_factor") or ZOOM_MIN
	set_zoom(math.max(ZOOM_MIN, current + offset))
end

bind_all({
	{
		mod("ALT + mouse_up"),
		function()
			adjust_zoom(ZOOM_STEP)
		end,
	},
	{
		mod("ALT + mouse_down"),
		function()
			adjust_zoom(-ZOOM_STEP)
		end,
	},
	{
		mod("ALT + mouse:272"),
		function()
			set_zoom(ZOOM_MIN)
		end,
	},
})
