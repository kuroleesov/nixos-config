# Hyprland: портал скриншотов, polkit-агент и скриншоты (сам конфиг — дотсы Caelestia, см. caelestia.nix)
{ pkgs, ... }:

{
  # Галка «Разрешить токен восстановления» в выборе экрана включена по умолчанию:
  # OBS, Discord и т.п. не спрашивают экран заново при каждом подключении
  xdg.configFile."hypr/xdph.conf".text = ''
    screencopy {
        allow_token_by_default = true
    }
  '';

  services.hyprpolkitagent.enable = true;
  # перезапуск при сбое (в модуле Home Manager нет Restart=) и только в Hyprland: в Plasma свой polkit-агент
  systemd.user.services.hyprpolkitagent = {
    Unit.ConditionEnvironment = "HYPRLAND_INSTANCE_SIGNATURE";
    Service = {
      Restart = "on-failure";
      RestartSec = 1;
    };
  };

  # Агент сопряжения Bluetooth: без него Caelestia не может подключить новое устройство
  services.blueman-applet.enable = true;

  home.packages = with pkgs; [
    hyprshot
    satty
  ];
}
