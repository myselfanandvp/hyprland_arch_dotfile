--    ╭────────────────────────────╮
--      WINDOW RULES
--    ╰────────────────────────────╯

local LARGE = "1108 648"
local SMALL = "530 480"
local TALL = "385 616"

-- Centered floating pop-ups: { name, match, size }. Add new ones here.
local popups = {
	{ "Yazi", { title = "yazi-float" }, LARGE },
	{ "Btop", { title = "btop-float" }, LARGE },
	{ "Term", { title = "float-term" }, LARGE },
	{ "Filepicker", { class = "xdg-desktop-portal-gtk" }, LARGE },
	{ "Screenpicker", { class = "xdg-desktop-portal-hyprland" }, LARGE },
	{ "SoundRecorder", { class = "org.gnome.SoundRecorder" }, SMALL },
	{ "Popsicle", { class = "AppRun.wrapped" }, SMALL },
	{ "Btrfs-Assistant", { class = "btrfs-assistant" }, LARGE },
	{ "calculator", { class = "org.gnome.Calculator", title = "Calculator" }, TALL },
	{ "LocalSend", { class = "localsend", title = "LocalSend" }, TALL },
}

for _, p in ipairs(popups) do
	hl.window_rule({ name = p[1], match = p[2], size = p[3], float = true, center = true, animation = "popin" })
end

-- Everything else
hl.window_rule({
	name = "google-meet",
	match = {
		title = "^.*meet\\.google\\.com is sharing.*$",
	},
	workspace = "special:google-meet silent",
})

hl.window_rule({
	name = "Brotracker-portal",
	match = {
		class = "brotracker-portal",
		title = "BroTracker Portal",
	},
	animation = "popin",
	workspace = "special:brotracker",
})

hl.window_rule({
	name = "xwayland-video-bridge-fixes",
	match = {
		class = "xwaylandvideobridge",
	},
	no_initial_focus = true,
	no_focus = true,
	no_anim = true,
	no_blur = true,
	max_size = "1 1",
})

hl.window_rule({
	name = "Tmux",
	match = {
		title = "tmux",
	},
	no_blur = false,
	opacity = 0.9,
	float = false,
})
