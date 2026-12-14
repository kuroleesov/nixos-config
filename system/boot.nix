# Ядро и загрузка
{ pkgs, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Дерево systemd-юнитов на tty12 при загрузке и выключении; отдаёт консоль экрану входа
  services.bootvine.enable = true;
  # иначе сообщения ядра до старта bootvine лезут на экран
  boot.consoleLogLevel = 3;

  # журнал не больше 5 ГБ: journald сам удаляет старые архивы сверх лимита
  services.journald.settings.Journal.SystemMaxUse = "5G";
}
