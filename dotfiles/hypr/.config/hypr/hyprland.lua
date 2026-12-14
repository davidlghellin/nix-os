-- Hyprland (>= 0.57): configuración en Lua. Migrada de hyprland.conf.
-- Wiki: https://wiki.hypr.land/configuring/
-- Stubs de la API (autocompletado): <hyprland>/share/hypr/stubs/hl.meta.lua

------------------
---- MONITORS ----
------------------

-- hyprctl monitors all
-- HDMI arriba del portátil
hl.monitor({ output = "eDP-1",    mode = "1920x1080@144", position = "0x0",     scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "2560x1080@60",  position = "0x-1080", scale = 1 })


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "thunar"
local menu        = "rofi -show run"


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar -c ~/.config/waybar/themes/left/config.jsonc -s ~/.config/waybar/themes/left/style.css")
    -- awww-daemon no termina nunca, así que con `&&` el `awww img` no llegaba a
    -- ejecutarse: hay que lanzarlo al fondo y esperar a que el socket esté listo.
    hl.exec_cmd([[awww-daemon & sleep 1 && awww img "$(cat ~/.cache/current_wallpaper 2>/dev/null || echo /etc/wallpapers/drosera.jpg)"]])
    hl.exec_cmd("radiotray-ng")
    hl.exec_cmd("swaync")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("wl-paste --type text --watch cliphist store") -- solo texto
    hl.exec_cmd("udiskie")
    hl.exec_cmd("swayosd-server")
    -- Scratchpads: las window rules de abajo los mandan a su special workspace
    hl.exec_cmd("kitty --class kitty-scratch")
    hl.exec_cmd("qalculate-gtk")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 2,

        border_size = 1,

        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = false,
        allow_tearing    = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = false,
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "es",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = true,
        },
    },
})

-- Gestos touchpad
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" }) -- cambiar workspace
hl.gesture({ fingers = 3, direction = "vertical",   action = "special" })   -- workspace especial


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

hl.bind(mainMod .. " + return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C",      hl.dsp.window.close())
hl.bind(mainMod .. " + M",      hl.dsp.exit())
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",      hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + space",  hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P",      hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J",      hl.dsp.layout("togglesplit")) -- dwindle

hl.bind("PRINT",         hl.dsp.exec_cmd([[hyprshot -m window -o ~/Images/Screenshots -f "screenshot_window_$(date +%Y%m%d_%H%M%S).png"]]))
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd([[hyprshot -m region -o ~/Images/Screenshots -f "screenshot_region_$(date +%Y%m%d_%H%M%S).png"]]))
hl.bind(mainMod .. " + L",  hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + N",  hl.dsp.exec_cmd("swaync-client -t -sw"))  -- centro de notificaciones
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd("show-keybindings"))      -- ayuda de atajos

hl.bind("CTRL + SHIFT + V", hl.dsp.exec_cmd([[cliphist list | rofi -dmenu -display-columns 2 -p "Search" | cliphist decode | wl-copy]]))

-- Foco, mover ventana (SHIFT) y redimensionar (CTRL, repetible) con flechas
local dirs = {
    left  = { -40,   0 },
    right = {  40,   0 },
    up    = {   0, -40 },
    down  = {   0,  40 },
}
for dir, d in pairs(dirs) do
    hl.bind(mainMod .. " + " .. dir,           hl.dsp.focus({ direction = dir }))
    hl.bind(mainMod .. " + SHIFT + " .. dir,   hl.dsp.window.move({ direction = dir }))
    hl.bind(mainMod .. " + CTRL + " .. dir,    hl.dsp.window.resize({ x = d[1], y = d[2], relative = true }), { repeating = true })
end

-- Workspaces 1-10 (tecla 0 = 10); SHIFT mueve la ventana
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpads
hl.bind("F12",                     hl.dsp.workspace.toggle_special("terminal"))
hl.bind(mainMod .. " + grave",     hl.dsp.workspace.toggle_special("calculator"))
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Rueda del ratón para recorrer workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Mover/redimensionar con SUPER + botón izq/dcho
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Teclas multimedia (SwayOSD); funcionan con pantalla bloqueada y se repiten
local osd = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("swayosd-client --output-volume raise"),       osd)
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("swayosd-client --output-volume lower"),       osd)
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), osd)
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),  osd)
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("swayosd-client --brightness raise"),          osd)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"),          osd)
hl.bind("XF86ScreenSaver",       hl.dsp.exec_cmd("brightnessctl s 0%"),                         osd)

-- playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Ignorar peticiones de maximizar
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Arreglo de arrastre con XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
    },
    no_focus = true,
})

-- Scratchpad: terminal desplegable (F12)
hl.window_rule({
    name  = "scratch-terminal",
    match = { class = "^(kitty-scratch)$" },
    float     = true,
    size      = "monitor_w*0.8 monitor_h*0.6",
    move      = "monitor_w*0.1 monitor_h*0.05",
    workspace = "special:terminal silent",
})

-- Scratchpad: calculadora
hl.window_rule({
    name  = "scratch-calculator",
    match = { class = "^(org.gnome.Calculator)$|^(qalculate-gtk)$|^(galculator)$" },
    float     = true,
    size      = "400 500",
    center    = true,
    workspace = "special:calculator silent",
})
