--    ╭────────────────────────────╮
--      HELPERS
--    ╰────────────────────────────╯

local vars = require("conf.vars")
local M = {}

function M.mod(bind)
	return vars.mod .. " + " .. bind
end

function M.exec(cmd)
	return hl.dsp.exec_cmd(cmd)
end

function M.script(name)
	return M.exec(vars.script_dir .. name)
end

function M.noctalia(subcmd)
	return M.exec(vars.ipc .. " " .. subcmd)
end

function M.active_layout()
	local ws = hl.get_active_workspace()
	return ws and ws.tiled_layout or hl.get_config("general.layout")
end

function M.bind_all(specs)
	for _, spec in ipairs(specs) do
		hl.bind(spec[1], spec[2], spec[3])
	end
end

return M
