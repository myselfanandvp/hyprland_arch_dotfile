--    ╭────────────────────────────╮
--      ANIMATIONS
--    ╰────────────────────────────╯

local curves = {
	snappyOut = { { 0.16, 1.0 }, { 0.30, 1.0 } }, -- Fast launch, silky deceleration
	smoothOut = { { 0.22, 1.0 }, { 0.36, 1.0 } }, -- Gentle, jitter-free settle for slides/moves
	linear = { { 0.00, 0.0 }, { 1.00, 1.0 } }, -- Zero-overhead opacity/layer transitions
}

for name, pts in pairs(curves) do
	hl.curve(name, { type = "bezier", points = pts })
end

-- Reusable presets (DRY single source of truth)
local presets = {
	win_open = { speed = 2.6, bezier = "snappyOut", style = "popin 82%" },
	win_close = { speed = 2.0, bezier = "snappyOut", style = "popin 85%" },
	win_move = { speed = 2.8, bezier = "smoothOut" },
	ws_slide = { speed = 3.0, bezier = "smoothOut", style = "slide" },
	layer_fade = { speed = 1.8, bezier = "linear", style = "fade" },
	disabled = { enabled = false, speed = 1, bezier = "linear" },
}

-- Map every Hyprland animation leaf to a preset
local leaf_map = {
	global = presets.win_move,
	windowsIn = presets.win_open,
	windowsOut = presets.win_close,
	windowsMove = presets.win_move,
	workspaces = presets.ws_slide,
	specialWorkspace = presets.ws_slide,
	layersIn = presets.layer_fade,
	layersOut = presets.layer_fade,
	border = presets.disabled, -- Solid border color doesn't need interpolation
	borderangle = presets.disabled,
}

for leaf, cfg in pairs(leaf_map) do
	hl.animation({
		leaf = leaf,
		enabled = cfg.enabled ~= false,
		speed = cfg.speed,
		bezier = cfg.bezier,
		style = cfg.style,
	})
end
