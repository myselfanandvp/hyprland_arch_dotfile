--    ╭──────────────────────────────────────╮
--    │    ╭────────────────────────────╮    │
--    │    │          Appearance        │    │
--    │    ╰────────────────────────────╯    │
--    ╰──────────────────────────────────────╯

hl.config({
	scrolling = {
		fullscreen_on_one_column = false,
	},

	dwindle = {
		preserve_split = true,
		smart_split = false,
		smart_resizing = true,
	},

	master = {
		new_status = "master",
		mfact = 0.55,
	},

	general = {
		gaps_in = 2,
		gaps_out = 3,
		border_size = 1,

		col = {
			active_border = "rgba(ffffffff)",
			inactive_border = "rgba(444444aa)",
		},

		layout = "dwindle",
		resize_on_border = true,
		extend_border_grab_area = 4,
		hover_icon_on_border = true,
		allow_tearing = false,
	},

	decoration = {
		rounding = 0,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		fullscreen_opacity = 1.0,

		dim_inactive = true,
		dim_strength = 0.08,
		dim_special = 0.25,

		blur = {
			enabled = true,
			size = 4, -- Reduced from 6 to cut fragment sampling radius
			passes = 2, -- 2 passes gives ~90% of the visual quality at ~50% GPU cost
			xray = false,
			vibrancy = 0.16,
			vibrancy_darkness = 0.1,
			brightness = 1.05,
			contrast = 1.0,
			noise = 0.01,
		},

		shadow = {
			enabled = false,
		},

		-- Disabled: 12x12 mesh deformation adds heavy per-frame shader load during moves
		wobble = {
			enabled = false,
		},
	},

	animations = {
		enabled = true,
	},

	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		force_default_wallpaper = 0,
		font_family = "JetBrainsMono Nerd Font",
		mouse_move_enables_dpms = true,
		key_press_enables_dpms = true,
		animate_manual_resizes = false,
		animate_mouse_windowdragging = false,
		render_unfocused_fps = 15,
		initial_workspace_tracking = 1,
	},

	cursor = {
		no_hardware_cursors = false,
		hotspot_padding = 1,
		inactive_timeout = 5,
		no_break_fs_vrr = false,
	},
})

--    ╭──────────────────────────────────────╮
--    │    ╭────────────────────────────╮    │
--    │    │          ANIMATIONS        │    │
--    │    ╰────────────────────────────╯    │
--    ╰──────────────────────────────────────╯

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
