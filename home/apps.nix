# Прикладные программы: KeePassXC, LibreOffice, мессенджеры, торренты, vysh (SSH) и утилиты
{ pkgs, inputs, ... }:
let
  # WebView (мини-приложения ботов) в Telegram-клиентах на NVIDIA + Wayland с WebKitGTK 2.54 падает с Error 71
  # или рисуется пустым. Помогает выключить explicit sync и Skia-композитинг WebKit; WEBKIT_DISABLE_DMABUF_RENDERER
  # не подходит: краш уходит, но страница рисуется только под курсором.
  # https://github.com/telegramdesktop/tdesktop/issues/31424
  # D-Bus-сервис тоже перенаправляем на обёртку: уведомления и tg://-ссылки запускают клиент через D-Bus
  fixWebview =
    pkg: bin: service:
    pkgs.symlinkJoin {
      inherit (pkg) name;
      paths = [ pkg ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram "$out/bin/${bin}" \
          --set __NV_DISABLE_EXPLICIT_SYNC 1 \
          --set WEBKIT_USE_SKIA_FOR_COMPOSITION 0

        service=share/dbus-1/services/${service}.service
        rm "$out/$service"
        substitute "${pkg}/$service" "$out/$service" \
          --replace-fail "${pkg}/bin/${bin}" "$out/bin/${bin}"
      '';
    };
in
{
  imports = [ inputs.vysh.homeModules.default ];

  home.packages = [
    pkgs.unstable.libreoffice-qt-stable
    pkgs.kdePackages.filelight
    pkgs.gnome-disk-utility
    pkgs.qbittorrent
    pkgs.proton-authenticator

    (fixWebview pkgs.telegram-desktop "Telegram" "org.telegram.desktop")
    (fixWebview pkgs.ayugram-desktop "AyuGram" "com.ayugram.desktop")
  ];

  programs.keepassxc.enable = true;

  # пароли хостов хранит в Secret Service (gnome-keyring включён в system/desktop.nix)
  programs.vysh.enable = true;

  # при первом запуске Element нужен флаг --password-store=gnome-libsecret
  programs.element-desktop.enable = true;
}
