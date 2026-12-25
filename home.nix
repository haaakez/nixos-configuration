{ config, pkgs, inputs, lib, ... }:
	
{
  home.username = "haakez";
  home.homeDirectory = "/home/haakez";
  home.file.".vscode-oss/extensions/haakez.graphite-mono-1.0.0".source = ./dotfiles/nixos/vscodium-theme;
  home.stateVersion = "25.11";
  home.sessionPath = [ "$HOME/.local/bin" ];

imports = [ 
    inputs.spicetify-nix.homeManagerModules.default
    ./hosts/removable-drives-home.nix
  ];
xdg.configFile = {
    "waybar".source = ./dotfiles/nixos/waybar;
    "fnott".source = ./dotfiles/nixos/fnott;
    "kitty".source = ./dotfiles/nixos/kitty;
    "fastfetch".source = ./dotfiles/nixos/fastfetch;
    "fuzzel".source = ./dotfiles/nixos/fuzzel;
    "btop".source = ./dotfiles/nixos/btop;
    "qt5ct".source = ./dotfiles/nixos/qt5ct;
    "qt6ct".source = ./dotfiles/nixos/qt6ct;
    "niri".source = ./dotfiles/nixos/niri;
    
    
  };

    gtk = {
      enable = true;
      theme = {
        name = "Graphite-Mono";
        package = pkgs.runCommand "graphite-mono-gtk-theme" {} ''
          mkdir -p "$out/share/themes"
          cp -r ${./dotfiles/nixos/gtk-theme} "$out/share/themes/Graphite-Mono"
        '';
      };
      gtk4.theme = config.gtk.theme;
      font = {
        name = "JetBrains Mono";
        size = 11;
      };
      iconTheme = {
        name = "Papirus-Dark";
        package = (pkgs.papirus-icon-theme.override { color = "grey"; }).overrideAttrs {
          dontFixup = true;
          postPatch = ''
            # Recolor only the gray folder variants, keeping Papirus aliases intact.
            find Papirus Papirus-Dark -type f -path '*/places/*-grey*.svg' \
              -exec sed -i -e 's/#8e8e8e/#b7aea0/g' -e 's/#727272/#8f8474/g' \
                -e 's/#e4e4e4/#f2eee6/g' {} +
          '';
        };
      };
    };
  
programs.firefox.profiles."haakez".settings = {
    "widget.wayland.transparent-background" = false;
    "widget.transparent-windows" = false;
    "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
    "gfx.webrender.all" = true;
  };
    programs.firefox.configPath = ".mozilla/firefox";
  home.file.".mozilla/firefox/9jokjkad.default/chrome/userChrome.css".text = ''
    *, *::before, *::after {
      font-family: "JetBrains Mono", monospace !important;
      font-size: 11pt !important;
      border-radius: 0 !important;
    }

    :root {
      --lwt-accent-color: #0d0d0d !important;
      --lwt-accent-color-inactive: #0d0d0d !important;
      --toolbar-bgcolor: #0d0d0d !important;
      --toolbar-background-color: #0d0d0d !important;
      --panel-background: #0d0d0d !important;
      --panel-color: #ffffff !important;
      --sidebar-background-color: #0d0d0d !important;
      --sidebar-border-color: #0d0d0d !important;
      color: #ffffff !important;
    }

    :root, window, body {
      background: #0d0d0d !important;
      appearance: none !important;
    }

    #navigator-toolbox, #sidebar-box, #sidebar-main {
      background: #0d0d0d !important;
      color: #ffffff !important;
      appearance: none !important;
    }

    #navigator-toolbox toolbar, #TabsToolbar, #nav-bar, #PersonalToolbar,
    .browser-toolbox-background {
      background: #0d0d0d !important;
      background-image: none !important;
      appearance: none !important;
    }

    #sidebar-main, #sidebar-box, #sidebar-splitter, #sidebar-launcher-splitter, #vertical-tabs {
      border: 0 !important;
      box-shadow: none !important;
      outline: none !important;
    }

    #sidebar-launcher-splitter {
      display: none !important;
    }

    menupopup, panel, .panel-arrowcontent {
      --panel-background: #0d0d0d !important;
      --panel-color: #ffffff !important;
    }
  '';
  home.file.".mozilla/firefox/9jokjkad.default/chrome/userContent.css".text = ''
    @-moz-document url("about:home"), url("about:newtab"), url("about:blank") {
      :root, body {
        --newtab-background-color: #0d0d0d !important;
        --newtab-background-color-secondary: #262626 !important;
        background-color: #0d0d0d !important;
      }
    }
  '';
  home.file.".mozilla/firefox/9jokjkad.default/user.js".text = ''
    user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
    user_pref("widget.wayland.transparent-background", false);
    user_pref("widget.transparent-windows", false);
    user_pref("sidebar.revamp", true);
    user_pref("sidebar.verticalTabs", true);
    user_pref("sidebar.visibility", "always-show");
    user_pref("sidebar.backupState", "{\"command\":\"\",\"panelOpen\":false,\"launcherExpanded\":false,\"launcherVisible\":true}");
    user_pref("browser.toolbars.bookmarks.visibility", "never");
  '';
programs.spicetify =
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.system};
    in
    {
      enable = true;
      
      theme = spicePkgs.themes.text;
    
            colorScheme = "custom"; 
            
            
            customColorScheme = {
              text = "ffffff";         
              subtext = "999999";      
              main = "0d0d0d";
              sidebar = "0d0d0d";
              player = "0d0d0d";
              card = "111111";         
              shadow = "0d0d0d";
              selectedRow = "222222";   
              button = "ffffff";   
              buttonActive = "cccccc";
              buttonDisabled = "444444";
              tabActive = "222222";  
              notification = "111111"; 
              notificationError = "ffffff"; 
              misc = "333333";
            };
      

      enabledExtensions = with spicePkgs.extensions; [
        adblock
        hidePodcasts
        shuffle
      ];
    };
    home.file.".local/share/icons/Papirus-Dark".source = "${config.gtk.iconTheme.package}/share/icons/Papirus-Dark";
    home.file.".local/share/themes/Graphite-Mono".source = "${config.gtk.theme.package}/share/themes/Graphite-Mono";
    dconf.settings = {
        "org/gnome/nautilus/preferences" = {
          show-image-thumbnails = "always";
          thumbnail-limit = lib.hm.gvariant.mkUint64 512;
        };
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
        };
      };
      qt = {
            enable = true;
            platformTheme.name = "gtk";
            style.name = "adwaita-dark";
          };
    programs.micro = {
      enable = true;
      settings = {
        colorscheme = "simple";
      };
    };
  home.packages = with pkgs; [
  	nodejs_24
    firefox
    telegram-desktop

    mpv
    imv
    cava
    mangohud

    kitty
    neovim
    vscodium
    darktable
    gimp
    gphoto2
    unityhub
    gamescope
	    fastfetch
    btop
    yazi
    kdePackages.ark
    kdePackages.kdenlive
    pavucontrol
    cmatrix
    peaclock
    prismlauncher

    waybar
    swaybg
    fuzzel
    wallust
    fnott
    polkit_gnome
    wl-clipboard
    cliphist
    grim
    slurp
    xwayland-satellite
    libnotify

    kdePackages.breeze
    kdePackages.qt6ct
    libsForQt5.qt5ct
    gemini-cli
    antigravity


    # 1. Microphone Toggle Script
    (writeShellScriptBin "toggle-mic" ''
      ${wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle

      if ${wireplumber}/bin/wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q "MUTED"; then
          ${libnotify}/bin/notify-send "Microphone" "DISABLED"
      else
          ${libnotify}/bin/notify-send "Microphone" "ENABLED"
      fi
    '')

    # 2. Dynamic Wallpaper Picker
    (writeShellScriptBin "wallpicker" ''
      WALL_DIR="$HOME/nixos-configuration/Wallpapers"
      TMP_FILE="/tmp/wall_picker_target"
      CACHE_FILE="$HOME/.cache/current_wallpaper"

      ${kitty}/bin/kitty --class "wall-picker" -e ${yazi}/bin/yazi "$WALL_DIR" --chooser-file="$TMP_FILE"

      if [ -s "$TMP_FILE" ]; then
          SELECTED=$(cat "$TMP_FILE")
          echo "$SELECTED" > "$CACHE_FILE"
          
          ${psmisc}/bin/killall swaybg 2>/dev/null || true
          ${swaybg}/bin/swaybg -i "$SELECTED" -m fill &
          
          rm "$TMP_FILE"
      fi
    '')
  ];
  programs.fish.shellAliases = {
      gemini = "npx --yes @google/gemini-cli";
    };

  programs.home-manager.enable = true;
}
