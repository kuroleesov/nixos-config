-- Настройки поверх caelestia-dots: грузятся последними и перекрывают их. Правка применяется через `hr`

-- Ввод: us/ru по Alt+Shift и Win+Space, мышь без ускорения (1:1 для osu!)
hl.config({
    input = {
        kb_layout      = "us,ru",
        kb_options     = "grp:alt_shift_toggle",
        repeat_rate    = 50,
        repeat_delay   = 250,
        follow_mouse   = 1,
        accel_profile  = "flat",
        force_no_accel = true,
        sensitivity    = 0,
    },
    general = {
        allow_tearing = true, -- для правила immediate (osu!, игры Steam)
    },
    misc = {
        vrr = 0,
    },
    render = {
        -- на 10-битном DP-2 скан-аут 8-битной полноэкранной игры (Quaver) дёргает модсет XB30↔XR24 → мерцание
        direct_scanout = 0,
        cm_auto_hdr    = 0,
    },
    cursor = {
        no_hardware_cursors = true, -- NVIDIA: иначе курсор мерцает или пропадает
    },
})

-- без него у Dolphin пустые «Открыть с помощью…» и ассоциации файлов
hl.env("XDG_MENU_PREFIX", "plasma-")

-- Win+Space отдельным биндом: XKB grp:win_space_toggle срабатывал и на SUPER+ALT+Space
hl.bind("SUPER + Space", hl.dsp.exec_cmd("hyprctl switchxkblayout all next"), { locked = true })

-- Мониторы: Acer VG271U (DP-2, 180 Гц, 10 бит) слева, Acer V245HL (HDMI-A-1) справа по нижнему краю
hl.monitor({ output = "DP-2", mode = "2560x1440@179.877", position = "0x0", scale = 1, vrr = 0, bitdepth = 10 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60.000", position = "2560x360", scale = 1 })

-- Более быстрые и лёгкие анимации
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.5, bezier = "emphasizedDecel", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2, bezier = "emphasizedAccel", style = "slide" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 2.5, bezier = "standard" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.5, bezier = "emphasizedDecel" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "emphasizedAccel" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "standard" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "standard" })
hl.animation({
    leaf    = "specialWorkspace",
    enabled = true,
    speed   = 2.5,
    bezier  = "specialWorkSwitch",
    style   = "slidefadevert 10%",
})
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "standard" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 3, bezier = "standard" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "standard" })

-- Без fade-анимации слоёв slurp и hyprpicker, чтобы рамка выделения не попадала на снимок
hl.layer_rule({ match = { namespace = "selection|hyprpicker" }, no_anim = true })

-- Скриншот области с фризом экрана сразу в буфер обмена
hl.bind(
    "SUPER + SHIFT + Q",
    hl.dsp.exec_cmd("pgrep -x slurp >/dev/null || hyprshot -m region --clipboard-only --freeze")
)

-- Блюр вкл/выкл
local blur_enabled = true
hl.bind("SUPER + SHIFT + B", function()
    blur_enabled = not blur_enabled
    hl.config({ decoration = { blur = { enabled = blur_enabled } } })
    hl.exec_cmd(
        blur_enabled and 'notify-send -t 1500 "Hyprland" "Блюр включён"'
            or 'notify-send -t 1500 "Hyprland" "Блюр выключен"'
    )
end)

-- AyuGram на своём спецворкспейсе по Win+A: тихо, плавающий, фиксированного размера и места, без блюра, скрыт на демках
hl.window_rule({
    match           = { class = "^(com|org)\\.ayugram\\.desktop$|[Aa]yu[Gg]ram" },
    workspace       = "special:ayugram silent",
    float           = true,
    size            = { 450, 1000 },
    move            = { 1000, 196 },
    no_blur         = true,
    opaque          = true,
    no_screen_share = true,
})
hl.bind("SUPER + A", function()
    local active_ws = hl.get_active_special_workspace()
    if active_ws and active_ws.name == "special:ayugram" then
        hl.dispatch(hl.dsp.workspace.toggle_special("ayugram"))
        return
    end

    local has_ayugram = false
    for _, w in ipairs(hl.get_windows() or {}) do
        if w.class and w.class:lower():find("ayugram", 1, true) then
            has_ayugram = true
            if not w.workspace or w.workspace.name ~= "special:ayugram" then
                hl.dispatch(hl.dsp.window.move({
                    window = "address:" .. w.address,
                    workspace = "special:ayugram",
                    follow = false,
                }))
            end
        end
    end

    if not has_ayugram then
        hl.dispatch(hl.dsp.exec_cmd("AyuGram", { workspace = "special:ayugram" }))
    end
    hl.dispatch(hl.dsp.workspace.toggle_special("ayugram"))
end)

-- Obsidian на special:todo (Win+R)
hl.window_rule({
    match     = { class = "^(md\\.obsidian\\.)?[Oo]bsidian$" },
    workspace = "special:todo",
})

-- Игры: osu! без tearing-задержек, непрозрачный и без засыпания экрана (игры Steam это получают от caelestia)
hl.window_rule({ match = { class = "osu!" }, immediate = true, opaque = true, idle_inhibit = "always" })

-- Свои места для программ
hl.window_rule({ match = { class = "librewolf" }, workspace = "1 silent" })
hl.window_rule({ match = { class = "org.telegram.desktop" }, workspace = "2 silent" })
hl.window_rule({ match = { class = "osu!" }, workspace = "3 silent" })
hl.window_rule({ match = { class = "^(code|codium)$" }, workspace = "3 silent" })
hl.window_rule({ match = { class = "dev.zed.Zed" }, workspace = "3 silent" })

-- OBS Studio: тихо открывается на спецворкспейсе (Win+S), плавающий, фиксированного размера, по центру
hl.window_rule({
    match     = { class = "com.obsproject.Studio" },
    workspace = "special:special silent",
    float     = true,
    size      = { 1200, 700 },
    center    = true,
})

-- Claude и ChatGPT тихо открываются на спецворкспейсе (Win+S)
hl.window_rule({ match = { class = "^(com\\.anthropic\\.Claude|chatgpt)$" }, workspace = "special:special silent" })

-- Spotifast на special:music (Win+M; запуск и перенос — в cli.json, toggles.music)
hl.window_rule({ match = { class = "^spotifast$" }, workspace = "special:music" })

hl.window_rule({ match = { class = "^kitty$" }, float = true, size = { 1100, 650 } })
hl.window_rule({ match = { class = "^GStreamer$" }, float = true, move = { 1000, 196 } })

hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    name = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, float = true })
hl.window_rule({ match = { class = "^(xdg-desktop-portal.*)$" }, float = true })
-- у caelestia правило PiP только с английским заголовком
hl.window_rule({
    match = { class = "^(librewolf)$", title = "^(Picture-in-Picture|Картинка в картинке)$" },
    float = true,
    pin   = true,
})

-- Первичная цветовая схема Caelestia внутри живой D-Bus-сессии (чтобы dconf применил GTK, иконки и color-scheme)
hl.on("hyprland.start", function()
    hl.exec_cmd("xdg-user-dirs-update")
    hl.exec_cmd(
        'test -f "${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/scheme.json" || caelestia scheme set -n caelestia -m dark'
    )
end)
