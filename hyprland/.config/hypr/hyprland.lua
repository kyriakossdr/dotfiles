-- hyprland.lua  —  migrated from hyprland.conf for Hyprland >= 0.55
-- Place at ~/.config/hypr/hyprland.lua
-- When this file exists, Hyprland ignores hyprland.conf.
-- After installing, run:  hyprctl reload   and   hyprctl configerrors

------------------
---- MONITORS ----
------------------
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- hl.monitor({ output = "DP-4", mode = "3440x1440@99", position = "0x0", scale = 1 })
-- hl.monitor({ output = "DP-5", mode = "2560x1440@179", position = "0x1440", scale = 1 })
-- hl.monitor({ output = "HDMI-A-3", mode = "1920x1080@60", position = "-1920x1080", scale = 1 })
-- Fallback: any newly plugged display gets auto-configured instead of staying black
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Workspace -> monitor bindings
-- hl.workspace_rule({ workspace = 1, monitor = "DP-5", default = true })
-- hl.workspace_rule({ workspace = 2, monitor = "DP-5" })
-- hl.workspace_rule({ workspace = 3, monitor = "DP-5" })
-- hl.workspace_rule({ workspace = 4, monitor = "DP-5" })
-- hl.workspace_rule({ workspace = 5, monitor = "HDMI-A-3" })
-- hl.workspace_rule({ workspace = 6, monitor = "HDMI-A-3" })
-- hl.workspace_rule({ workspace = 7, monitor = "HDMI-A-3" })
-- hl.workspace_rule({ workspace = 8, monitor = "DP-4" })

-- DUAL MONITOR SETUP
hl.monitor({ output = "DP-4", mode = "2560x1440@179", position = "0x1440", scale = 1 })
hl.monitor({ output = "HDMI-A-2", mode = "1920x1080@60", position = "-1920x1080", scale = 1 })
hl.workspace_rule({ workspace = 1, monitor = "DP-4", default = true })
hl.workspace_rule({ workspace = 2, monitor = "DP-4" })
hl.workspace_rule({ workspace = 3, monitor = "DP-4" })
hl.workspace_rule({ workspace = 4, monitor = "DP-4" })
hl.workspace_rule({ workspace = 5, monitor = "HDMI-A-2" })
hl.workspace_rule({ workspace = 6, monitor = "HDMI-A-2" })
hl.workspace_rule({ workspace = 7, monitor = "HDMI-A-2" })

---------------------
---- MY PROGRAMS ----
---------------------
local terminal = "ghostty"
local fileManager = "nautilus"
local menu = "hyprlauncher"

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
	hl.exec_cmd("waybar & hyprpaper & swaync")
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("easyeffects")
	hl.exec_cmd("discord")
	hl.exec_cmd("kitty")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("nm-applet")
	hl.exec_cmd("blueman-applet")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "22")
hl.env("HYPRCURSOR_SIZE", "22")
-- Added: run Electron apps (Discord, VS Code) natively on Wayland + Firefox Wayland
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("MOZ_ENABLE_WAYLAND", "1")

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
	general = {
		gaps_in = 3,
		gaps_out = 5,
		border_size = 2,
		col = {
			active_border = { colors = { "rgba(aaaaaaee)", "rgba(444444ee)" }, angle = 45 },
			inactive_border = "rgba(2a2a2aaa)",
		},
		resize_on_border = false,
		allow_tearing = false,
		layout = "dwindle",
	},

	decoration = {
		rounding = 6,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		shadow = {
			enabled = true,
			range = 20,
			render_power = 3,
			color = 0x88000000, -- rgba(00000088)
		},
		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
		},
	},

	animations = {
		enabled = true,
	},
})

-- Animation curves
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

-- Layouts
hl.config({ dwindle = { preserve_split = true } })
hl.config({ master = { new_status = "master" } })

----------------
----  MISC  ----
----------------
hl.config({
	misc = {
		force_default_wallpaper = -1,
		disable_hyprland_logo = false,
		initial_workspace_tracking = 0,
	},
})

---------------
---- INPUT ----
---------------
hl.config({
	input = {
		kb_layout = "us, gr",
		kb_variant = "",
		kb_model = "",
		kb_options = "grp:ctrl_space_toggle",
		kb_rules = "",
		follow_mouse = 1,
		sensitivity = -0.4, -- -1.0 - 1.0, 0 means no modification
		touchpad = {
			natural_scroll = false,
		},
	},
})

-- Per-device config
hl.device({
	name = "razer-razer-basilsk-x-hyperspeed",
	accel_profile = "flat",
	sensitivity = 0,
})
hl.device({
	name = "keychron-keychron-k2-pro",
	repeat_rate = 50,
	repeat_delay = 200,
	middle_button_emulation = false,
})
hl.device({
	name = "keychron-keychron-receiver-keyboard",
	repeat_rate = 50,
	repeat_delay = 200,
	middle_button_emulation = false,
})

---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER"

hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.layout("togglesplit"))

-- Screenshots (hyprshot)
hl.bind("Print", hl.dsp.exec_cmd("hyprshot -m window --clipboard-only"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))
hl.bind("SHIFT + ALT + 3", hl.dsp.exec_cmd("hyprshot -m window --clipboard-only"))
hl.bind("SHIFT + ALT + 4", hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))

-- Move focus with mainMod + vim keys (h/l/k/j)
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "d" }))

-- Move window with mainMod + SHIFT + vim keys
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.move({ direction = "d" }))

-- Switch workspace (mainMod + 0-9) / move window to workspace (mainMod + SHIFT + 0-9)
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad / special workspace
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Move/resize windows with mainMod + LMB/RMB drag
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Volume / brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Media (requires playerctl)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------
-- Ignore maximize requests from all apps
hl.window_rule({
	name = "suppress-maximize",
	match = { class = ".*" },
	suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
	name = "fix-xwayland-drags",
	match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
	no_focus = true,
})

-- App placement (your intentional workspace assignments)
hl.window_rule({ name = "easyeffects-ws6", match = { title = "^(Easy Effects)$" }, workspace = "6 silent" })
hl.window_rule({ name = "discord-updater-ws5", match = { title = "^(Discord Updater)$" }, workspace = "5 silent" })
hl.window_rule({ name = "discord-ws5", match = { title = "^(Discord)$" }, workspace = "5 silent" })
hl.window_rule({ name = "kitty-ws2", match = { class = "^(kitty)$" }, workspace = "2 silent" })

-- Rusty's Retirement game overlay
hl.window_rule({
	name = "rusty-retirement",
	match = { title = "Rusty's Retirement" },

	-- float = true,
	-- pin = true, -- shows on all workspaces; delete to keep it on one

	size = "monitor_w 296", -- full width, 350px tall (monitor_w = 100%)

	no_blur = true,
	no_shadow = true,
	opacity = "1 override",
})
