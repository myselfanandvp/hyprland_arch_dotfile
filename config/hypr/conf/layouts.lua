--    ╭────────────────────────────╮
--      TILING LAYOUTS
--    ╰────────────────────────────╯

hl.config({
	general = {
		layout = "master",
	},
	master = {
		new_status = "master",
		mfact = 0.5,
	},
	dwindle = {
		preserve_split = true,
		smart_split = false,
		smart_resizing = true,
	},
	scrolling = {
		direction = "right",
		column_width = 0.5,
		fullscreen_on_one_column = true,
		follow_focus = true,
		focus_fit_method = 1,
		wrap_focus = false,
	},
	binds = {
		pass_mouse_when_bound = false,
	},
})
