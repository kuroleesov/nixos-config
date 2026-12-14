# Системные пакеты: доступны всем пользователям и root. Программы с настройками — в home/ (programs.<имя>)
{ inputs, pkgs, ... }:

{
  services.usbmuxd.enable = true;

  environment.systemPackages = with pkgs; [
    # консольные утилиты
    neovim
    vim
    wget
    curl
    git
    fastfetch
    sl
    cmatrix
    nodejs
    python3 # для простых скриптов и агентов
    python3Packages.pip
    claude-code
    ffmpeg
    # кодеки GStreamer (путь задан в system/desktop.nix)
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    rsync
    lsof # открытые файлы
    psmisc # killall, pstree, fuser
    file # тип файла
    btop # монитор ресурсов

    # сеть
    nmap
    traceroute
    uxplay
    libimobiledevice

    # приложения
    chatgpt
    antigravity-hub # приложение Antigravity (менеджер агентов), не IDE
    codex # в PATH для /astra-review (делегация ревью в ChatGPT)
    inputs.cowabunga-lite.packages.${pkgs.stdenv.hostPlatform.system}.default
    figma-linux
    mpv
    feishin
    cava
    vscode
    vesktop
    discord
    fluxer-bin
    easyeffects
    spotifast
    nicotine-plus
    zoom-us
    obsidian
    prismlauncher
    deadlock-mod-manager
    davinci-resolve

    # железо и диагностика
    pciutils # lspci
    usbutils # lsusb
    parted
    androidenv.androidPkgs.platform-tools # adb и fastboot

    # nix-утилиты
    nix-output-monitor
    nvd
    nix-tree
    nixfmt
    nil

    # архивы
    unzip
    zip
    p7zip
    unrar
  ];
}
