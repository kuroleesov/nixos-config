# Caelestia: оболочка (бар, лаунчер, уведомления, блокировка), её дотсы для Hyprland, foot, starship, micro
# и живые настройки из home/desktop/caelestia/ и home/desktop/fastfetch/ (правки без пересборки)
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) system;
  inherit (config.lib.file) mkOutOfStoreSymlink;
  repo = "${config.home.homeDirectory}/nixos-config/home/desktop";
  wallpapers = "${config.home.homeDirectory}/Pictures/Wallpapers";

  # Вместо изолированного fonts.conf из трёх шрифтов вшиваем системный /etc/fonts/fonts.conf,
  # иначе программы из лаунчера Caelestia не видят остальные шрифты и эмодзи.
  # Патч QML привязан к закреплённой версии caelestia-shell. Патчи бара под special:* с id=null
  # убраны: upstream 40bb89f (Hyprland 0.57) сам различает воркспейсы по адресу
  caelestiaShellFixed =
    (inputs.caelestia-shell.packages.${system}.with-cli.override {
      makeFontsConf = _: "/etc/fonts/fonts.conf";
    }).overrideAttrs
      (old: {
        postPatch = (old.postPatch or "") + ''
          # Краш при отключении монитора (quickshell-mirror/quickshell#1596): окно обоев удаляется отложенно,
          # и ShaderEffectSource из WallpaperImpl освобождает текстуру через уже удалённое окно (SIGSEGV
          # в QQuickWindow::scheduleRenderJob). modelData обнуляется раньше, поэтому выгружаем обои, пока окно живо
          substituteInPlace modules/background/Background.qml \
            --replace-fail \
              'active: Config.background.wallpaperEnabled' \
              'active: !!win.modelData && Config.background.wallpaperEnabled'
        '';
      });

  # Дотсы Caelestia под NixOS: шелл запускает systemd (caelestia.service), polkit-агент — hyprpolkitagent,
  # а путей Arch /usr/lib/... здесь нет
  caelestiaDots = pkgs.runCommand "caelestia-dots-nixos" { } ''
    cp -r ${inputs.caelestia-dots} "$out"
    chmod -R u+w "$out"
    sed -i \
      -e '/caelestia shell -d/d' \
      -e '\|/usr/lib/polkit-gnome/|d' \
      -e '\|/usr/lib/geoclue-2.0/|d' \
      -e '/gammastep/d' \
      "$out/hypr/hyprland/execs.lua"
  '';

  # hypr/* пофайлово, кроме scheme/: туда Caelestia пишет current.lua, каталог должен быть записываемым
  hyprFiles =
    dir: prefix:
    lib.concatMapAttrs (
      name: kind:
      let
        rel = if prefix == "" then name else "${prefix}/${name}";
      in
      if rel == "scheme" then
        { }
      else if kind == "directory" then
        hyprFiles (dir + "/${name}") rel
      else
        { "hypr/${rel}".source = "${caelestiaDots}/hypr/${rel}"; }
    ) (builtins.readDir dir);

  live = path: mkOutOfStoreSymlink "${repo}/${path}";
in
{
  imports = [ inputs.caelestia-shell.homeManagerModules.default ];

  programs.caelestia = {
    enable = true;
    package = caelestiaShellFixed;
    systemd = {
      enable = true;
      target = "graphical-session.target";
    };
    cli.enable = true;
  };

  xdg.configFile = hyprFiles (inputs.caelestia-dots + "/hypr") "" // {
    "hypr/scheme/default.lua".source = "${caelestiaDots}/hypr/scheme/default.lua";

    "uwsm" = {
      source = "${caelestiaDots}/uwsm";
      recursive = true;
    };
    "foot/foot.ini".source = "${caelestiaDots}/foot/foot.ini";
    "starship.toml".source = "${caelestiaDots}/starship.toml";
    "micro/settings.json".source = "${caelestiaDots}/micro/settings.json";

    "caelestia/hypr-vars.lua".source = live "caelestia/hypr-vars.lua";
    "caelestia/hypr-user.lua".source = live "caelestia/hypr-user.lua";
    "caelestia/shell.json".source = live "caelestia/shell.json";
    "caelestia/cli.json".source = live "caelestia/cli.json";

    # Полный fastfetch по команде `ff`, мини — приветствие fish
    "fastfetch/config.jsonc".source = live "fastfetch/config.jsonc";
    "fastfetch/mini.jsonc".source = live "fastfetch/mini.jsonc";

    # Один путь к обоям для caelestia.service и caelestia-cli
    "environment.d/20-caelestia.conf".text = ''
      CAELESTIA_WALLPAPERS_DIR=${wallpapers}
    '';
  };

  home.sessionVariables.CAELESTIA_WALLPAPERS_DIR = wallpapers;

  # Конфиги, которые Caelestia и программы перезаписывают сами: кладутся один раз, если их ещё нет
  home.activation.seedCaelestia = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.config/btop" "$HOME/.config/Thunar" "$HOME/.config/hypr/scheme" \
      "$HOME/.local/state/caelestia" "${wallpapers}"

    if [ ! -e "$HOME/.config/btop/btop.conf" ]; then
      install -m 0644 "${caelestiaDots}/btop/btop.conf" "$HOME/.config/btop/btop.conf"
    fi

    for f in "${caelestiaDots}/thunar/"*; do
      base="$(basename "$f")"
      [ -e "$HOME/.config/Thunar/$base" ] || install -m 0644 "$f" "$HOME/.config/Thunar/$base"
    done
  '';
}
