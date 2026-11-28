# Fish как системная оболочка
{
  programs.fish = {
    enable = true;

    # Home Manager переопределяет эти настройки для пользователей, но для root они остаются.
    # Не «ls = la»: встроенная la из fish сама зовёт ls, и выходит бесконечная рекурсия
    shellAliases = {
      "ls" = "ls -lAh";
    };

    interactiveShellInit = ''
      set -g fish_greeting
    '';
  };
}
