# pc-1: i5-12400F (без встроенной графики), RTX 4060, мониторы DP-2 + HDMI-A-1
{
  config,
  pkgs,
  user,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./disks.nix
    ../../system
    ../../system/hardware/nvidia.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;

  # Консоль (bootvine) и экран входа только на DP-2 в 2560x1440: с HDMI консоль ужимается до 1920x1080 на обоих.
  # video=…:d гасит HDMI-A-1 и для Hyprland, поэтому на время входа пользователя он включается обратно
  # Зависания всей системы без логов: Patriot P300 (NVMe без DRAM) виснет в глубоком сне APST, отключаем энергосбережение NVMe и PCIe
  boot.kernelParams = [ "video=HDMI-A-1:d" "nvme_core.default_ps_max_latency_us=0" "pcie_aspm=off" ];
  systemd.services.hdmi-for-session = {
    description = "Enable HDMI-A-1 while the user is logged in";
    # shortcut: uid 1000 зашит, при смене uid пользователя поправить
    wantedBy = [ "user@1000.service" ];
    partOf = [ "user@1000.service" ];
    before = [ "user@1000.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = "echo detect > /sys/class/drm/card*-HDMI-A-1/status";
    preStop = "echo off > /sys/class/drm/card*-HDMI-A-1/status";
  };

  # RTX 4060 в простое падает до 210 МГц и разгоняется только через 0.5–1 с,
  # поэтому анимация переключения воркспейсов шла на холодной карте и фризила.
  # Нижняя граница 1000 МГц, верхнюю не ограничиваем; в простое карта ест на несколько ватт больше
  systemd.services.gpu-min-clock = {
    description = "Lock NVIDIA minimum graphics clock";
    # lact 0.10 стоит After=multi-user.target, поэтому от multi-user.target был бы цикл и systemd выкидывал юнит
    wantedBy = [ "graphical.target" ];
    after = [ "lactd.service" ];
    serviceConfig = {
      Type = "oneshot";
      # после обновления драйвера до перезагрузки загружен старый модуль ядра и nvidia-smi падает
      # с «Driver/library version mismatch», что валило активацию switch; в этом случае юнит пропускается
      ExecCondition = "${pkgs.gnugrep}/bin/grep -qF ' ${config.hardware.nvidia.package.version} ' /proc/driver/nvidia/version";
    };
    script = "${config.hardware.nvidia.package.bin}/bin/nvidia-smi --lock-gpu-clocks=1000,3000";
  };
  # shortcut: не проверял, сбрасывает ли сон блокировку частот; переприменяем после пробуждения на всякий случай
  powerManagement.resumeCommands = "systemctl restart --no-block gpu-min-clock.service";

  # Dual-boot с Windows 11: она держит аппаратные часы (RTC) в местном времени, Linux тоже
  time.hardwareClockInLocalTime = true;
  # в этом режиме ни systemd-timesyncd, ни ядро не пишут время в RTC, а save-hwclock из nixpkgs убран;
  # без записи RTC остаётся в UTC и Windows после перезагрузки отстаёт на часовой пояс.
  # Поэтому после каждой NTP-синхронизации записываем местное время в RTC сами
  # acpi_tad (ACPI-часы прошивки) отбирает у CMOS-часов rtc0 и /dev/rtc, а запись в него падает с EIO;
  # без него rtc0 — rtc_cmos, и hwclock пишет в настоящие часы
  boot.blacklistedKernelModules = [ "acpi_tad" ];
  # модулем rtc_cmos грузится уже после того, как systemd сдвинул часы на пояс, и выставляет их из RTC
  # заново как UTC (+3 ч до первой NTP-синхронизации); из initrd он успевает раньше этого сдвига
  boot.initrd.kernelModules = [ "rtc_cmos" ];
  systemd.services.sync-rtc-localtime = {
    description = "Write NTP-synchronized system time to RTC in local time";
    after = [ "systemd-timesyncd.service" ];
    wantedBy = [ "multi-user.target" ];
    unitConfig = {
      # synchronized появляется после первой синхронизации, до неё RTC не трогаем
      ConditionPathExists = [
        "/dev/rtc"
        "/run/systemd/timesync/synchronized"
      ];
      StartLimitIntervalSec = 0;
    };
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.util-linux}/bin/hwclock --systohc --localtime --noadjfile";
    };
  };
  # timesyncd трогает этот файл после каждой успешной синхронизации
  systemd.paths.sync-rtc-localtime = {
    description = "Watch NTP synchronization state to update local RTC";
    wantedBy = [ "multi-user.target" ];
    pathConfig.PathChanged = "/run/systemd/timesync/synchronized";
  };

  networking.hostName = "pc-1";

  # Bluetooth (управляется из Caelestia, сопряжение через blueman)
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;

  # OpenTabletDriver для Wacom CTL-472: демон и udev-правила; модуль ядра wacom уходит в blacklist
  hardware.opentabletdriver.enable = true;

  users.users.${user}.description = "k";

  system.stateVersion = "26.05"; # Не менять
}
