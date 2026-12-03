--    ╭────────────────────────────╮
--      SCREENSHOTS, CLIPBOARD, MEDIA, BRIGHTNESS
--    ╰────────────────────────────╯

local vars = require("conf.vars")
local lib = require("conf.lib")
local mod = lib.mod
local exec = lib.exec
local bind_all = lib.bind_all

bind_all({
	{ mod("ALT + P"), exec("hyprshot -m window -o " .. vars.screenshot_dir) },
	{ mod("SHIFT + P"), exec("hyprshot -m region -o " .. vars.screenshot_dir) },
	{ mod("SHIFT + V"), exec("cliphist list | rofi -dmenu | cliphist decode | wl-copy") },
	{ mod("ALT + SHIFT + D"), exec("cliphist wipe") },
})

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
