--    ╭────────────────────────────╮
--      DISPLAY POWER
--    ╰────────────────────────────╯

local vars = require("conf.vars")
local lib = require("conf.lib")
local mod = lib.mod
local bind_all = lib.bind_all

bind_all({
	{
		mod("O"),
		function()
			hl.timer(function()
				hl.dispatch(hl.dsp.dpms({
					monitor = vars.monitors.primary,
					action = "disable",
				}))
			end, {
				timeout = 600,
				type = "oneshot",
			})
		end,
	},
	{
		mod("SHIFT + O"),
		hl.dsp.dpms({
			monitor = vars.monitors.primary,
			action = "enable",
		}),
	},
})

bind_all({
	{
		mod("CTRL + O"),
		function()
			hl.timer(function()
				hl.dispatch(hl.dsp.dpms({
					monitor = vars.monitors.secondary,
					action = "disable",
				}))
			end, {
				timeout = 600,
				type = "oneshot",
			})
		end,
	},
	{
		mod("CTRL + SHIFT + O"),
		hl.dsp.dpms({
			monitor = vars.monitors.secondary,
			action = "enable",
		}),
	},
})
