# Ядро и загрузка
{ pkgs, ... }:

{
  # ядро 7.x из unstable: там NVIDIA 595.104 собирается под 7.2
  boot.kernelPackages = pkgs.unstable.linuxPackages_latest;

  # Дерево systemd-юнитов на tty12 при загрузке и выключении; отдаёт консоль экрану входа
  services.bootvine.enable = true;
  # иначе сообщения ядра до старта bootvine лезут на экран
  boot.consoleLogLevel = 3;

  # журнал не больше 5 ГБ: journald сам удаляет старые архивы сверх лимита
  services.journald.settings.Journal.SystemMaxUse = "5G";
}
