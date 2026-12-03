--    ╭──────────────────────────────────────╮
--    │    ╭────────────────────────────╮    │
--    │    │           Inputs           │    │
--    │    ╰────────────────────────────╯    │
--    ╰──────────────────────────────────────╯

hl.config({
	input = {
		kb_layout = "us",
		follow_mouse = 1,
		sensitivity = 1,
		accel_profile = "adaptive",

		touchpad = {
			natural_scroll = false,
			tap_to_click = true,
			disable_while_typing = true,
		},
	},
})

hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

hl.gesture({
	fingers = 3,
	direction = "up",
	action = "fullscreen",
	mode = "maximize",
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	mods = "SUPER",
	action = "scroll_move",
})

hl.gesture({
	fingers = 2,
	direction = "pinch",
	mods = "ALT",
	action = "cursor_zoom",
	zoom_level = 1,
	mode = "live",
})
