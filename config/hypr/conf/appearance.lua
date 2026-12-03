--    ╭──────────────────────────────────────╮
--    │    ╭────────────────────────────╮    │
--    │    │          Appearance        │    │
--    │    ╰────────────────────────────╯    │
--    ╰──────────────────────────────────────╯

hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 3,
		border_size = 1,

		col = {
			active_border = "rgba(ffffffff)",
			inactive_border = "rgba(444444aa)",
		},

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
		mouse_move_enables_dpms = false,
		key_press_enables_dpms = false,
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
