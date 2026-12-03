--    ╭────────────────────────────╮
--      SHARED VALUES: change apps, monitors and paths here
--    ╰────────────────────────────╯

return {
	mod = "SUPER",
	ipc = "noctalia msg",
	script_dir = "~/.config/hypr/scripts/",
	screenshot_dir = "~/Pictures/Screenshots/",
	apps = {
		terminal = "kitty",
		terminal_alt = "wezterm",
		file_manager = "yazi",
		browser = "google-chrome-stable",
		mail = "thunderbird",
		editor = "code",
		brotracker = "brotracker",
		color_picker = "hyprpicker -a",
	},
	monitors = {
		primary = "eDP-1",
		secondary = "HDMI-A-1",
	},
}
