--    ╭────────────────────────────╮
--      HYPRLAND ENTRY POINT: only loads modules
--    ╰────────────────────────────╯

require("conf.monitors")
require("conf.autostart")
require("conf.input")
require("conf.appearance")
require("conf.animations")
require("conf.layouts")
require("conf.binds")
require("conf.rules.workspaces")
require("conf.rules.windows")
require("conf.rules.layers")

-- Optional per-machine overrides in conf/local.lua (not tracked by git)
if package.searchpath("conf.local", package.path) then
	require("conf.local")
end


-- For Noctalia Color templates
require("noctalia").apply_theme()
