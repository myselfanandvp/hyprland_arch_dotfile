--    ╭──────────────────────────────────────╮
--    │    ╭────────────────────────────╮    │
--    │    │        KEY BINDINGS        │    │
--    │    ╰────────────────────────────╯    │
--    ╰──────────────────────────────────────╯

-- ╭────────────────────────────╮
-- │       CONFIGURATION        │
-- ╰────────────────────────────╯

local MAIN_MOD = "SUPER"
local IPC = "noctalia msg"
local SCRIPT_DIR = "~/.config/hypr/scripts/"
local SCREENSHOT_DIR = "~/Pictures/Screenshots/"

local APPS = {
	terminal = "kitty",
	terminal_alt = "wezterm",
	file_manager = "yazi",
	browser = "google-chrome-stable",
	mail = "thunderbird",
	editor = "code",
	brotracker = "brotracker",
	color_picker = "hyprpicker -a",
}

local MONITOR = "eDP-1"
local MONITOR2 = "HDMI-A-1"

-- ╭────────────────────────────╮
-- │          HELPERS           │
-- ╰────────────────────────────╯

local function mod(bind)
	return MAIN_MOD .. " + " .. bind
end

local function exec(cmd)
	return hl.dsp.exec_cmd(cmd)
end

local function script(name)
	return exec(SCRIPT_DIR .. name)
end

local function noctalia(subcmd)
	return exec(IPC .. " " .. subcmd)
end

local function active_layout()
	local ws = hl.get_active_workspace()
	return ws and ws.tiled_layout or hl.get_config("general.layout")
end

local function bind_all(specs)
	for _, spec in ipairs(specs) do
		hl.bind(spec[1], spec[2], spec[3])
	end
end

-- ╭────────────────────────────╮
-- │      GLOBAL SETTINGS       │
-- ╰────────────────────────────╯

hl.config({
	["misc.mouse_move_enables_dpms"] = false,
	["misc.key_press_enables_dpms"] = false,
	binds = {
		pass_mouse_when_bound = false,
	},
	general = {
		layout = "master",
	},
	master = {
		mfact = 0.5,
	},
	scrolling = {
		direction = "right",
		column_width = 0.5,
		fullscreen_on_one_column = true,
		follow_focus = true,
		focus_fit_method = 1,
		wrap_focus = false,
	},
})

-- ╭────────────────────────────╮
-- │        CURSOR ZOOM         │
-- ╰────────────────────────────╯

local ZOOM_STEP = 0.8
local ZOOM_MIN = 1.0

local function set_zoom(value)
	hl.config({
		cursor = {
			zoom_factor = value,
		},
	})
end

local function adjust_zoom(offset)
	local current = hl.get_config("cursor.zoom_factor") or ZOOM_MIN
	set_zoom(math.max(ZOOM_MIN, current + offset))
end

bind_all({
	{
		mod("ALT + mouse_up"),
		function()
			adjust_zoom(ZOOM_STEP)
		end,
	},
	{
		mod("ALT + mouse_down"),
		function()
			adjust_zoom(-ZOOM_STEP)
		end,
	},
	{
		mod("ALT + mouse:272"),
		function()
			set_zoom(ZOOM_MIN)
		end,
	},
})

-- ╭────────────────────────────╮
-- │        APPLICATIONS        │
-- ╰────────────────────────────╯

bind_all({
	-- Terminals & editors
	{ mod("RETURN"), exec(APPS.terminal) },
	{ "ALT + RETURN", exec(APPS.terminal_alt) },
	{ mod("T"), script("kitty_toggle.sh") },
	{ mod("B"), script("btop_toggle.sh") },

	-- Browser & mail
	{ mod("SHIFT + B"), exec(APPS.browser) },
	{ mod("SHIFT + I"), exec(APPS.browser .. " --incognito") },
	{ mod("CTRL + M"), exec(APPS.mail) },

	-- Utilities & trackers
	{ mod("D"), exec(APPS.brotracker) },
	{ mod("ALT + B"), hl.dsp.workspace.toggle_special("brotracker") },
	{ mod("U"), exec(APPS.color_picker) },
	{ mod("P"), script("hyprpicker.sh") },

	-- File managers
	{ mod("Y"), exec(APPS.terminal .. " -e " .. APPS.file_manager) },
	{ mod("E"), script("yazi.sh") },
	{ mod("ALT + E"), script("filemanager.sh") },
})

-- ╭────────────────────────────╮
-- │     DISPLAY MANAGEMENT     │
-- ╰────────────────────────────╯

bind_all({
	{
		mod("O"),
		function()
			hl.timer(function()
				hl.dispatch(hl.dsp.dpms({
					monitor = MONITOR,
					action = "disable",
				}))
			end, {
				timeout = 600,
				type = "oneshot",
			})
		end,
	},
	{
		mod("SHIFT + O"),
		hl.dsp.dpms({
			monitor = MONITOR,
			action = "enable",
		}),
	},
})

bind_all({
	{
		mod("CTRL + O"),
		function()
			hl.timer(function()
				hl.dispatch(hl.dsp.dpms({
					monitor = MONITOR2,
					action = "disable",
				}))
			end, {
				timeout = 600,
				type = "oneshot",
			})
		end,
	},
	{
		mod("CTRL + SHIFT + O"),
		hl.dsp.dpms({
			monitor = MONITOR2,
			action = "enable",
		}),
	},
})
-- ╭────────────────────────────╮
-- │     WINDOW & NAVIGATION    │
-- ╰────────────────────────────╯

local DIRS = {
	H = { name = "left", scroll = "focus l", group = "l" },
	J = { name = "down", scroll = "focus r", group = "d" },
	K = { name = "up", scroll = "focus l", group = "u" },
	L = { name = "right", scroll = "focus r", group = "r" },
}

local function focus_dir(dir_name, scroll_cmd)
	if active_layout() == "scrolling" and scroll_cmd then
		hl.dispatch(hl.dsp.layout(scroll_cmd))
	else
		hl.dispatch(hl.dsp.focus({ direction = dir_name }))
	end
end

for key, info in pairs(DIRS) do
	bind_all({
		{
			mod(key),
			function()
				focus_dir(info.name, (key == "H" or key == "L") and info.scroll or nil)
			end,
		},
		{
			mod("SHIFT + " .. key),
			hl.dsp.window.move({ direction = info.name }),
		},
		{
			mod("CTRL + " .. key),
			hl.dsp.window.move({ into_group = info.group }),
		},
	})
end

local RESIZES = {
	{ mod("SHIFT + LEFT"), "-20 0" },
	{ mod("SHIFT + RIGHT"), "20 0" },
	{ mod("SHIFT + UP"), "0 -20" },
	{ mod("SHIFT + DOWN"), "0 20" },
}

for _, r in ipairs(RESIZES) do
	hl.bind(r[1], exec("hyprctl dispatch resizeactive " .. r[2]))
end

local function resize_active_window(direction)
	local layout = active_layout()
	local delta = direction * 0.05
	local window = hl.get_active_window()

	if window and window.floating then
		hl.dispatch(exec("hyprctl dispatch resizeactive " .. (direction > 0 and "40 0" or "-40 0")))
	elseif layout == "scrolling" then
		hl.dispatch(hl.dsp.layout("colresize " .. (delta > 0 and "+" or "") .. delta))
	elseif layout == "master" then
		hl.dispatch(hl.dsp.layout("mfact " .. (delta > 0 and "+" or "") .. delta))
	elseif layout == "dwindle" then
		hl.dispatch(hl.dsp.layout("splitratio " .. (delta > 0 and "+" or "") .. delta))
	else
		-- Keep the bindings useful for layouts without a layout-specific resize message.
		hl.dispatch(exec("hyprctl dispatch resizeactive " .. (direction > 0 and "40 0" or "-40 0")))
	end
end

local function reset_active_window_size()
	local layout = active_layout()
	local window = hl.get_active_window()

	if window and window.floating then
		hl.dispatch(exec("hyprctl dispatch resizeactive exact 50% 50%"))
	elseif layout == "scrolling" then
		hl.dispatch(hl.dsp.layout("colresize 0.5"))
	elseif layout == "master" then
		hl.dispatch(hl.dsp.layout("mfact exact 0.5"))
	elseif layout == "dwindle" then
		hl.dispatch(hl.dsp.layout("splitratio 1.0 exact"))
	else
		hl.dispatch(exec("hyprctl dispatch resizeactive exact 50% 50%"))
	end
end

bind_all({
	{
		mod("bracketleft"),
		function()
			resize_active_window(1)
		end,
	},
	{
		mod("bracketright"),
		function()
			resize_active_window(-1)
		end,
	},
	{ mod("R"), reset_active_window_size },
})

bind_all({
	{ mod("Q"), hl.dsp.window.close() },
	{ mod("V"), hl.dsp.window.float({ action = "toggle" }) },
	{ mod("F"), hl.dsp.window.fullscreen({ mode = 1 }) },
	{ mod("M"), hl.dsp.window.fullscreen({ mode = 0 }) },
	{ mod("TAB"), hl.dsp.focus({ workspace = "previous" }) },

	-- Layout-aware actions
	{
		mod("A"),
		function()
			if active_layout() == "dwindle" then
				hl.dispatch(hl.dsp.layout("togglesplit"))
			end
		end,
	},
	{
		mod("C"),
		function()
			if active_layout() == "scrolling" then
				hl.dispatch(hl.dsp.layout("center"))
			else
				hl.dispatch(exec(APPS.editor))
			end
		end,
	},
	{
		mod("mouse_up"),
		function()
			if active_layout() == "scrolling" then
				hl.dispatch(hl.dsp.layout("focus l"))
			else
				hl.dispatch(hl.dsp.focus({ direction = "up" }))
			end
		end,
	},
	{
		mod("mouse_down"),
		function()
			if active_layout() == "scrolling" then
				hl.dispatch(hl.dsp.layout("focus r"))
			else
				hl.dispatch(hl.dsp.focus({ direction = "down" }))
			end
		end,
	},
})

-- ╭────────────────────────────╮
-- │         WORKSPACES         │
-- ╰────────────────────────────╯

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

-- ╭────────────────────────────╮
-- │          GROUPING          │
-- ╰────────────────────────────╯

bind_all({
	{ mod("G"), hl.dsp.group.toggle() },
	{ mod("CTRL + G"), hl.dsp.window.move({ out_of_group = true }) },
	{ mod("ALT + TAB"), hl.dsp.group.next() },
	{ mod("ALT + SHIFT + TAB"), hl.dsp.group.prev() },
})

-- ╭────────────────────────────╮
-- │        MOUSE BINDS         │
-- ╰────────────────────────────╯

bind_all({
	{ mod("mouse:272"), hl.dsp.window.drag(), { mouse = true } },
	{
		mod("mouse:273"),
		hl.dsp.window.fullscreen({ mode = 1, action = "toggle" }),
		{ mouse = true },
	},
})

-- ╭────────────────────────────╮
-- │   SCREENSHOTS & CLIPBOARD  │
-- ╰────────────────────────────╯

bind_all({
	{ mod("ALT + P"), exec("hyprshot -m window -o " .. SCREENSHOT_DIR) },
	{ mod("SHIFT + P"), exec("hyprshot -m region -o " .. SCREENSHOT_DIR) },
	{ mod("SHIFT + V"), exec("cliphist list | rofi -dmenu | cliphist decode | wl-copy") },
	{ mod("ALT + SHIFT + D"), exec("cliphist wipe") },
})

-- ╭────────────────────────────╮
-- │     MEDIA & BRIGHTNESS     │
-- ╰────────────────────────────╯

local STEP_BINDS = {
	{
		"XF86AudioRaiseVolume",
		"wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ && swayosd-client --output-volume raise",
	},
	{
		"XF86AudioLowerVolume",
		"wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && swayosd-client --output-volume lower",
	},
	{
		"XF86MonBrightnessUp",
		"brightnessctl -e4 -n2 set 5%+ && swayosd-client --brightness raise",
	},
	{
		"XF86MonBrightnessDown",
		"brightnessctl -e4 -n2 set 5%- && swayosd-client --brightness lower",
	},
}

for _, item in ipairs(STEP_BINDS) do
	hl.bind(item[1], exec(item[2]), { locked = true, repeating = true })
end

bind_all({
	{ "XF86AudioMute", exec("swayosd-client --output-volume mute-toggle"), { locked = true } },
	{ "XF86AudioMicMute", exec("swayosd-client --input-volume mute-toggle"), { locked = true } },
	{ "XF86AudioNext", exec("playerctl next"), { locked = true } },
	{ "XF86AudioPause", exec("playerctl play-pause"), { locked = true } },
	{ "XF86AudioPlay", exec("playerctl play-pause"), { locked = true } },
	{ "XF86AudioPrev", exec("playerctl previous"), { locked = true } },
})

-- ╭────────────────────────────╮
-- │      NOCTALIA & LAYOUT     │
-- ╰────────────────────────────╯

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
