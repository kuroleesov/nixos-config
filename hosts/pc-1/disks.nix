{ ... }:

# Дополнительные диски. nofail — если диска нет или он не монтируется, система всё равно загрузится.
# x-gvfs-show показывает диски в боковой панели Nemo.
let
  # ntfs-3g: если Windows оставила раздел «грязным» (быстрый запуск/гибернация),
  # он сам смонтируется только на чтение
  ntfsOptions = [
    "rw"
    "uid=1000"
    "gid=100"
    "dmask=022"
    "fmask=133"
    "windows_names" # не даёт создавать имена файлов, запрещённые в Windows
    "noatime"
    "nofail"
    "x-systemd.device-timeout=10s"
    "x-gvfs-show"
  ];
in
{
  boot.supportedFilesystems = [ "ntfs" ];

  # HDD 1 ТБ (Seagate ST31000528AS), NTFS, метка «НЕ ТРОГАТЬ» — данные, НЕ форматировать.
  fileSystems."/mnt/hdd" = {
    device = "/dev/disk/by-uuid/D81EBC6D1EBC4672";
    fsType = "ntfs-3g";
    options = ntfsOptions;
  };

  # SSD 240 ГБ (Kingston SHFS37A240G) целиком под Windows 11, здесь её диск C:.
  # Не по метке: в служебном разделе MSR осталась старая ext4-метка «ssd»
  fileSystems."/mnt/windows" = {
    device = "/dev/disk/by-uuid/B4F8E4EDF8E4AEB4";
    fsType = "ntfs-3g";
    options = ntfsOptions;
  };

  services.fstrim.enable = true; # еженедельный TRIM для SSD
}
