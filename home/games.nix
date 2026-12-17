# Игры: Touhou (thcrap через Proton), Steam Guard
{ pkgs, ... }:
let
  thcrapProton = pkgs.thcrap-steam-proton-wrapper.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace thcrap_proton \
        --replace-fail "run '\$THPRAC_FOLDER/thprac.exe'" "run '\$THPRAC_FOLDER/thprac.exe' --attach"
    '';
  });
in
{
  home.packages = [
    pkgs.steamguard-cli
    thcrapProton
    pkgs.zenity # Нужен thcrap_proton для диалогов настройки и ошибок
  ];
}
