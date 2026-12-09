# Шрифты и шрифты по умолчанию
{ pkgs, ... }:

{
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
      nerd-fonts.caskaydia-cove # моно Caelestia
      rubik # интерфейс Caelestia
      # Google Sans Flex не ставим: Caelestia грузит свою версию из assets, а две разные версии одного
      # семейства Qt путает (шейпит по одной, рисует другой), и «1» в часах бара рисовалась как «#»
      inter
      material-symbols
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      iosevka
      roboto
      plus-jakarta-sans
      corefonts # Microsoft Core Fonts (unfree)
      source-serif-pro
    ];
    fontconfig.defaultFonts = {
      sansSerif = [
        "Rubik"
        "Inter"
        "Noto Sans"
      ];
      monospace = [
        "JetBrainsMono Nerd Font"
        "CaskaydiaCove Nerd Font"
      ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
