# Рабочий стол: SilentSDDM, Hyprland (UWSM), Plasma, раскладка, порталы, печать
{ pkgs, user, ... }:

{
  # Экран входа SDDM с темой SilentSDDM; keyring разблокируется паролем входа
  programs.silentSDDM = {
    enable = true;
    theme = "catppuccin-mocha";
  };
  security.pam.services.sddm.enableGnomeKeyring = true;

  # Hyprland через UWSM: правильно поднимает graphical-session.target,
  # от которого стартует systemd-сервис Caelestia.
  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  services.displayManager.defaultSession = "hyprland-uwsm";

  # KDE Plasma оставлен запасной сессией (выбирается на экране входа).
  services.desktopManager.plasma6.enable = true;

  services.xserver.xkb = {
    layout = "us,ru";
    options = "grp:alt_shift_toggle";
  };

  # Всё, что ждут Caelestia и Hyprland
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.polkit.enable = true;
  # rebuild с новыми пакетами перезапускает polkit, а запущенный при входе hyprpolkitagent у нового polkitd
  # не зарегистрирован → pkexec «no polkit agent». Перезапускаем агент следом; «+» — от root, «-» — при загрузке сессии ещё нет
  systemd.services.polkit.serviceConfig.ExecStartPost =
    "+-${pkgs.systemd}/bin/systemctl --user -M ${user}@ --no-block try-restart hyprpolkitagent.service";

  # Единый диалог выбора файлов: всё, что идёт через портал (Flatpak, AppImage, GTK4, Chromium/Electron),
  # получает GTK-диалог хоста. Маршруты в секции hyprland: hyprland-portals.conf из xdph
  # перебивает common, а файл из /etc/xdg побеждает файл из пакета.
  # Plasma читает свой kde-portals.conf и этим не затрагивается
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config = {
      hyprland = {
        default = [
          "hyprland"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
      };
      common = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      };
    };
  };

  # Демон для `ydotool type` (вставка последнего из буфера по Ctrl+Shift+Alt+V в Caelestia)
  programs.ydotool.enable = true;
  users.users.${user}.extraGroups = [ "ydotool" ];

  # Запись экрана Caelestia без pkexec (обёртка gsr-kms-server с cap_sys_admin)
  programs.gpu-screen-recorder.enable = true;

  # Тёмная тема по умолчанию, пока Caelestia не применила свою схему; без блокировки — схема её меняет
  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        gtk-theme = "adw-gtk3-dark";
        icon-theme = "Papirus-Dark";
      };
    }
  ];

  environment.systemPackages = with pkgs; [
    # для привязок и скриптов дотсов Caelestia
    foot
    qtengine # тема Qt (QT_QPA_PLATFORMTHEME=qtengine)
    darkly
    kdePackages.frameworkintegration
    bibata-cursors
    micro
    pwvucontrol
    trash-cli # trash-empty при старте Hyprland
    xdg-user-dirs
    swappy
    dart-sass

    wl-clipboard
    cliphist
    playerctl
    brightnessctl
    networkmanagerapplet
    adw-gtk3
    papirus-icon-theme
    hyprpicker
    grim
    slurp
  ];

  services.gvfs.enable = true; # корзина, флешки и сетевые папки в Nemo

  services.printing.enable = true;

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1"; # Electron/Chromium (VSCode и т.п.) нативно на Wayland
    # кодеки GStreamer для Showtime, Loupe и превью в Nemo
    GST_PLUGIN_SYSTEM_PATH_1_0 = "/run/current-system/sw/lib/gstreamer-1.0";
  };
}
