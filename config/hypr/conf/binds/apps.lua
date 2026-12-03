--    ╭────────────────────────────╮
--      APPLICATIONS
--    ╰────────────────────────────╯

local vars = require("conf.vars")
local lib = require("conf.lib")
local mod = lib.mod
local exec = lib.exec
local script = lib.script
local bind_all = lib.bind_all

bind_all({
	-- Terminals & editors
	{ mod("RETURN"), exec(vars.apps.terminal) },
	{ "ALT + RETURN", exec(vars.apps.terminal_alt) },
	{ mod("T"), script("toggle.sh term") },
	{ mod("B"), script("toggle.sh btop") },

	-- Browser & mail
	{ mod("SHIFT + B"), exec(vars.apps.browser) },
	{ mod("SHIFT + I"), exec(vars.apps.browser .. " --incognito") },
	{ mod("CTRL + M"), exec(vars.apps.mail) },

	-- Utilities & trackers
	{ mod("D"), exec(vars.apps.brotracker) },
	{ mod("ALT + B"), hl.dsp.workspace.toggle_special("brotracker") },
	{ mod("U"), exec(vars.apps.color_picker) },
	{ mod("P"), script("toggle.sh picker") },

	-- File managers
	{ mod("Y"), exec(vars.apps.terminal .. " -e " .. vars.apps.file_manager) },
	{ mod("E"), script("toggle.sh yazi") },
	{ mod("ALT + E"), script("toggle.sh files") },
})
