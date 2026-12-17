# Пакеты для всех пользователей. Пользовательские пакеты и настройки приложений — в home/.
{ inputs, pkgs, ... }:

{
  services.usbmuxd.enable = true;

  environment.systemPackages = with pkgs; [
    # Терминал и файлы
    neovim
    vim
    wget
    curl
    git
    fastfetch
    sl
    cmatrix
    rsync
    lsof # открытые файлы
    psmisc # killall, pstree, fuser
    file # тип файла
    btop # монитор ресурсов
    unzip
    zip
    p7zip
    unrar

    # Разработка и ИИ
    nodejs
    python3
    python3Packages.pip
    vscode
    chatgpt
    antigravity-hub # приложение Antigravity (менеджер агентов), не IDE
    claude-code
    codex # в PATH для /astra-review (делегация ревью в ChatGPT)
    bubblewrap # bwrap для песочницы Codex

    # Общение, заметки и дизайн
    figma-linux
    vesktop
    discord
    fluxer-bin
    nicotine-plus
    zoom-us
    obsidian

    # Аудио, видео и игры
    mpv
    feishin
    cava
    easyeffects
    spotifast
    davinci-resolve
    prismlauncher
    deadlock-mod-manager

    # Кодеки GStreamer (путь задан в system/desktop.nix)
    ffmpeg
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav

    # Сеть и устройства
    nmap
    traceroute
    uxplay
    libimobiledevice
    inputs.cowabunga-lite.packages.${pkgs.stdenv.hostPlatform.system}.default
    pciutils # lspci
    usbutils # lsusb
    parted
    androidenv.androidPkgs.platform-tools # adb и fastboot

    # Nix
    nix-output-monitor
    nvd
    nix-tree
    nixfmt
    nil
  ];
}
