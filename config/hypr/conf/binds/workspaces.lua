--    ╭────────────────────────────╮
--      WORKSPACES
--    ╰────────────────────────────╯

local lib = require("conf.lib")
local mod = lib.mod
local bind_all = lib.bind_all

for i = 1, 10 do
	local key = tostring(i % 10)
	bind_all({
		{ mod(key), hl.dsp.focus({ workspace = i }) },
		{ "CTRL + " .. key, hl.dsp.window.move({ workspace = i }) },
	})
end

bind_all({
	{ mod("SHIFT + N"), hl.dsp.window.move({ workspace = "emptyn" }) },
	{ mod("CTRL + N"), hl.dsp.window.move({ workspace = "emptyn", follow = false }) },

	-- Special workspaces
	{ mod("ALT + S"), hl.dsp.workspace.toggle_special("magic") },
	{ mod("ALT + SHIFT + S"), hl.dsp.window.move({ workspace = "special:magic" }) },
	{ "ALT + M", hl.dsp.workspace.toggle_special("spotify") },
})
