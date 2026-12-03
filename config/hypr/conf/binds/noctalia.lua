--    ╭────────────────────────────╮
--      NOCTALIA & LAYOUT SWITCHING
--    ╰────────────────────────────╯

local lib = require("conf.lib")
local mod = lib.mod
local noctalia = lib.noctalia
local bind_all = lib.bind_all

local LAYOUT_CYCLE = { "master", "dwindle", "scrolling" }

bind_all({
	{ mod("SPACE"), noctalia("panel-toggle launcher") },
	{
		mod("SHIFT + M"),
		function()
			hl.config({ general = { layout = "master" } })
		end,
	},
	{
		mod("SHIFT + D"),
		function()
			hl.config({ general = { layout = "dwindle" } })
		end,
	},
	{
		mod("SHIFT + S"),
		function()
			hl.config({ general = { layout = "scrolling" } })
		end,
	},
	{ mod("N"), noctalia("panel-toggle noctalia/notes:panel") },
	{ mod("S"), noctalia("panel-toggle control-center") },
	{ mod("COMMA"), noctalia("settings-toggle") },
	{ mod("PERIOD"), noctalia("panel-toggle launcher /emo") },
	{ mod("X"), noctalia("panel-toggle session") },
	{ mod("W"), noctalia("panel-toggle wallpaper") },
	{ mod("ALT + L"), noctalia("session lock") },
	{ "ALT + TAB", noctalia("window-switcher hold") },
	{
		"CTRL + TAB",
		function()
			local current = hl.get_config("general.layout")
			for i, layout in ipairs(LAYOUT_CYCLE) do
				if layout == current then
					hl.config({ general = { layout = LAYOUT_CYCLE[i % #LAYOUT_CYCLE + 1] } })
					return
				end
			end
			hl.config({ general = { layout = LAYOUT_CYCLE[1] } })
		end,
	},
})
