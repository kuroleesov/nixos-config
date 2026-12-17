# LibreWolf: профиль, расширения, userChrome/userContent и поисковые движки
{ pkgs, inputs, ... }:
let
  profileName = "pc-1"; # Имя существующего профиля и его каталога
in
{
  # Отключение штатных горячих клавиш (в модуле firefox home-manager такой опции нет)
  home.file.".librewolf/${profileName}/customKeys.json" = {
    force = true;
    text = builtins.toJSON {
      key_search = { };
      key_search2 = { };
      printKb = { };
      key_savePage = { };
      key_closeWindow = { };
      openFileKb = { };
      key_privatebrowsing = { };
      key_newNavigator = { };
      focusURLBar2 = { };
      key_switchTextDirection = { };
      key_findAgain2 = { };
      key_findPrevious2 = { };
      key_gotoHistory = { };
      viewBookmarksSidebarKb = { };
      viewGenaiChatSidebarKb = { };
      viewOpenTabsSidebarKb = { };
      toggleSidebarKb = { };
      key_toggleReaderMode = { };
      key_togglePictureInPicture = { };
      viewBookmarksToolbarKb = { };
      key_sanitize = { };
      bookmarkAllTabsKb = { };
      key_openAddons = { };
      key_viewInfo = { };
      key_screenshot = { };
    };
  };

  programs.librewolf = {
    enable = true;

    languagePacks = [
      "en-GB"
      "ru"
    ];

    profiles.${profileName} = {
      id = 0;
      name = profileName;
      isDefault = true;

      # Часть правил взята из https://git.symlinx.net/daccfiles/tree/.config/browser_stuff/
      # и https://github.com/mbnuqw/sidebery#how-to-hide-native-tabs
      userChrome = ''
        /* Прозрачная панель закладок при скрытых вкладках */
        :root[customtitlebar] #navigator-toolbox[tabs-hidden] > #PersonalToolbar {
          background-color: transparent !important;
          color: inherit !important;
        }

        /* Themed (pywalfox) right-click menu */
        .menupopup-arrowscrollbox {
          background: var(--lwt-accent-color) !important;
          color: var(--lwt-text-color) !important;
        }

        menupopup menu,
        menupopup menuitem {
          color: var(--lwt-text-color) !important;
        }

        menupopup menu[_moz-menuactive="true"]:not([disabled="true"]),
        menupopup menuitem[_moz-menuactive="true"]:not([disabled="true"]) {
          background: color-mix(
            in srgb,
            var(--lwt-accent-color) 82%,
            var(--lwt-text-color)
          ) !important;
        }

        /* Скрываем заголовок боковой панели Sidebery */
        #sidebar-panel-header {
          display: none !important;
        }

        #main-window {
          /* Hide horizontal native tabs toolbar */
          #TabsToolbar >* {
            display: none !important;
          }

          /* Hide new Firefox sidebar, restyle addon's sidebar */
          #sidebar-main, #sidebar-container, #sidebar-launcher-splitter {
            display: none !important;
          }
          #sidebar-box {
            padding: 0 !important;
            border-radius: 0 !important;
            border: none !important;
          }
          #sidebar-box #sidebar {
            box-shadow: none !important;
            border: none !important;
            outline: none !important;
            border-radius: 0 !important;
          }
          #sidebar-splitter {
            --splitter-width: 3px !important;
            min-width: var(--splitter-width) !important;
            width: var(--splitter-width) !important;
            padding: 0 !important;
            margin: 0 calc(-1*var(--splitter-width) + 1px) 0 0 !important;
            border: 0 !important;
            opacity: 0 !important;
          }
        }

        * { border-radius: 4px !important; }

        /* Hide close firefox button (not tab) */
        .titlebar-buttonbox-container {
            display: none !important;
        }
      '';

      userContent = ''
        @-moz-document url-prefix("about:") {
          * {
            border-radius: 4px !important;
          }

          /* Hide settings button */
          .personalizeButtonWrapper {
            display: none !important;
          }
        }
      '';

      extensions.packages = with inputs.firefox-addons.packages.x86_64-linux; [
        vimium
        ublock-origin
        darkreader
        proton-pass
        refined-github
        pywalfox
        clearurls
        sidebery
      ];

      settings = {
        "intl.locale.requested" = "ru,en-US"; # запасной (второй) язык, если перевод на первом неполный

        "extensions.autoDisableScopes" = 0; # автоматически включать дополнения

        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = true;
        "sidebar.verticalTabs.dragToPinPromo.dismissed" = true;

        "toolkit.legacyUserProfileCustomizations.stylesheets" = true; # включить userChrome.css и userContent.css

        "browser.startup.page" = 3; # открывать прошлые окна и вкладки
        "browser.sessionstore.newTabOnRestore" = true; # плюс новая вкладка
        "browser.settings-redesign.promo.dismissed" = true;
        "browser.toolbars.bookmarks.visibility" = "newtab";
        "browser.compactmode.show" = true;
        "browser.uidensity" = 1;
        "browser.uiCustomization.navBarWhenVerticalTabs" = ''
          ["reset-pbm-toolbar-button","back-button","forward-button","vertical-spacer","customizableui-special-spring4","customizableui-special-spring5","customizableui-special-spring6","urlbar-container","customizableui-special-spring9","customizableui-special-spring8","customizableui-special-spring7","downloads-button","unified-extensions-button"]
        '';
        "browser.uiCustomization.state" = ''
          {"placements":{"widget-overflow-fixed-list":[],"unified-extensions-area":["_3c078156-979c-498b-8990-85f7987dd929_-browser-action","_d7742d87-e61d-4b78-b8a1-b469842139fa_-browser-action","ublock0_raymondhill_net-browser-action","pywalfox_frewacom_org-browser-action","78272b6fa58f4a1abaac99321d503a20_proton_me-browser-action","_a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad_-browser-action","addon_darkreader_org-browser-action","_e844d8ad-7f10-4de7-ad36-13c95d10aae4_-browser-action","_74145f27-f039-47ce-a470-a662b129930a_-browser-action"],"nav-bar":["ai-window-toggle","reset-pbm-toolbar-button","back-button","forward-button","vertical-spacer","customizableui-special-spring4","customizableui-special-spring5","customizableui-special-spring6","urlbar-container","customizableui-special-spring9","customizableui-special-spring8","customizableui-special-spring7","downloads-button","unified-extensions-button"],"toolbar-menubar":["menubar-items"],"TabsToolbar":[],"vertical-tabs":["tabbrowser-tabs"],"PersonalToolbar":["personal-bookmarks"]},"seen":["reset-pbm-toolbar-button","pywalfox_frewacom_org-browser-action","78272b6fa58f4a1abaac99321d503a20_proton_me-browser-action","_a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad_-browser-action","_d7742d87-e61d-4b78-b8a1-b469842139fa_-browser-action","addon_darkreader_org-browser-action","ublock0_raymondhill_net-browser-action","developer-button","screenshot-button","_e844d8ad-7f10-4de7-ad36-13c95d10aae4_-browser-action","_3c078156-979c-498b-8990-85f7987dd929_-browser-action","_74145f27-f039-47ce-a470-a662b129930a_-browser-action"],"dirtyAreaCache":["unified-extensions-area","nav-bar","TabsToolbar","vertical-tabs","toolbar-menubar","PersonalToolbar"],"currentVersion":26,"newElementCount":11}
        '';
        "browser.translations.automaticallyPopup" = false;
        "browser.search.suggest.enabled" = true;
        "browser.urlbar.suggest.searches" = true;
        "browser.nova.enabled" = false; # новый редизайн Firefox: about-страницы лучше, но остальное (например, строка поиска) хуже

        "findbar.highlightAll" = true; # подсвечивать все совпадения в Ctrl+F

        "media.videocontrols.picture-in-picture.video-toggle.enabled" = false; # не пользуюсь

        "layout.css.devPixelsPerPx" = 1.2;

        "privacy.resistFingerprinting" = true;
        "privacy.resistFingerprinting.letterboxing" = false; # без рамок вокруг страницы; размер окна сайтам теперь виден
        "privacy.sanitize.sanitizeOnShutdown" = false;

        "network.trr.mode" = 5; # отключить DNS over HTTPS и использовать системный DNS

        "identity.fxaccounts.enabled" = true;
        "services.sync.declinedEngines" = "addons,prefs,addresses,creditcards,passwords"; # синхронизировать только закладки, открытые вкладки и историю
      };

      search = {
        default = "ddg";
        force = true;

        engines = {
          # Поиск по пакетам и опциям Nix
          nix-packages = {
            name = "Nix packages";
            urls = [
              {
                template = "https://search.nixos.org/packages";
                params = [
                  {
                    name = "type";
                    value = "packages";
                  }
                  {
                    name = "channel";
                    value = "unstable";
                  }
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];

            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            definedAliases = [ "@np" ];
          };

          nixos-options = {
            name = "NixOS options";
            urls = [
              {
                template = "https://search.nixos.org/options";
                params = [
                  {
                    name = "type";
                    value = "options";
                  }
                  {
                    name = "channel";
                    value = "unstable";
                  }
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];

            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake-white.svg";
            definedAliases = [ "@no" ];
          };

          nix-hm-options = {
            name = "Nix Home Manager options";
            urls = [
              {
                template = "https://search.nixos.org/options";
                params = [
                  {
                    name = "type";
                    value = "options";
                  }
                  {
                    name = "channel";
                    value = "unstable";
                  }
                  {
                    name = "source";
                    value = "home_manager";
                  }
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];

            icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake-white.svg";
            definedAliases = [ "@hm" ];
          };

          github = {
            name = "GitHub repos";
            urls = [
              {
                template = "https://github.com/search";
                params = [
                  {
                    name = "q";
                    value = "{searchTerms}";
                  }
                  {
                    name = "type";
                    value = "repositories";
                  }
                ];
              }
            ];

            icon = "https://github.githubassets.com/favicons/favicon.svg";
            definedAliases = [
              "@gh"
              "@git"
            ];
          };

          youtube = {
            name = "Youtube";
            urls = [
              {
                template = "https://www.youtube.com/results";
                params = [
                  {
                    name = "search_query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];

            icon = "https://www.google.com/s2/favicons?domain=youtube.com";
            definedAliases = [ "@yt" ];
          };

          # Скрыть mojeek и startpage
          mojeek.metaData.hidden = true;
          startpage.metaData.hidden = true;
        };
      };
    };
  };
}
