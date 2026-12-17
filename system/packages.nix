# Пакеты для всех пользователей. Пользовательские пакеты и настройки приложений — в home/.
{ inputs, pkgs, ... }:

let
  # AgyClient скрывает системный заголовок только на Windows. Включаем это и на Linux.
  agyclient =
    inputs.agyclient.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs
      (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace lib/main.dart \
            --replace-fail 'if (Platform.isWindows) {' 'if (Platform.isWindows || Platform.isLinux) {'
        '';
      });
  appId = "dev.gitveu.agy_client";

  # Во flake AgyClient нет ярлыка. Из Antigravity берём только сервер, без интерфейса Hub.
  agyclientDesktop = pkgs.symlinkJoin {
    inherit (agyclient) name;
    paths = [
      agyclient
      (pkgs.makeDesktopItem {
        name = appId;
        desktopName = "AgyClient";
        exec = "agy_client";
        icon = appId;
        startupWMClass = appId;
        categories = [ "Development" ];
      })
    ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      install -Dm644 ${inputs.agyclient}/docs/images/agyclient.svg \
        "$out/share/icons/hicolor/scalable/apps/${appId}.svg"
      install -Dm755 ${pkgs.antigravity-hub}/share/antigravity/resources/bin/language_server \
        "$out/libexec/agyclient/language_server"
      wrapProgram "$out/bin/agy_client" \
        --set-default AGY_LANGUAGE_SERVER_BIN "$out/libexec/agyclient/language_server"
    '';
  };
in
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
    agyclientDesktop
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
