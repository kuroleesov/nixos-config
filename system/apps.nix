# Приложения с системной частью: Firefox, Claude Desktop, Flatpak, LocalSend, D-Bus-сервисы
{
  pkgs,
  lib,
  inputs,
  ...
}:

{
  programs.firefox = {
    enable = true;
    languagePacks = [
      "en-GB"
      "ru"
    ];

    # Дополнения из LibreWolf, которых не было в Firefox. Профиль не трогаем: ставятся при запуске, дальше обновляются сами
    policies.ExtensionSettings = lib.listToAttrs (
      map
        (
          addon:
          lib.nameValuePair addon.addonId {
            installation_mode = "normal_installed";
            install_url = "file://${addon}/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}/${addon.addonId}.xpi";
          }
        )
        (
          with inputs.firefox-addons.packages.x86_64-linux;
          [
            vimium
            darkreader
            proton-pass
            refined-github
            pywalfox
            sidebery
          ]
        )
    );
  };

  programs.claude-desktop = {
    enable = true;
    # На Hyprland Electron не узнаёт окружение и берёт хранилище basic_text: safeStorage выключен,
    # токены живут только в памяти, и после каждого перезапуска надо входить заново.
    # Флаг направляет его в gnome-keyring. .desktop в пакете вызывает bin/claude-desktop по полному пути,
    # поэтому флаг вшит в сам лаунчер, а не в отдельную обёртку
    package =
      inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop.overrideAttrs
        (old: {
          postFixup = old.postFixup + ''
            substituteInPlace "$out/bin/claude-desktop" \
              --replace-fail 'exec "$wrapped" "$@"' 'exec "$wrapped" --password-store=gnome-libsecret "$@"'
          '';
        });
  };

  # Flatpak + Flathub (приложения ставятся: flatpak install flathub <id>)
  services.flatpak.enable = true;
  systemd.services.flatpak-repo = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    path = [ pkgs.flatpak ];
    script = ''
      flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    '';
  };

  programs.localsend = {
    enable = true;
    openFirewall = true;
  };

  # Loupe и Showtime — DBusActivatable, им нужны свои D-Bus-сервисы
  services.dbus.packages = [
    pkgs.loupe
    pkgs.showtime
  ];
}
