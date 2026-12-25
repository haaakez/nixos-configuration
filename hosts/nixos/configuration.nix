{ config, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ../removable-drives.nix ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options= "--delete-older-than 7d";
  };
  services.printing.enable = true;
  services.printing.drivers = [ pkgs.cnijfilter2 ];
  hardware.sane.enable = true;
  environment.pathsToLink = [ "/share/nautilus-python/extensions" ];
  programs.dconf.profiles.user.databases = [{
    settings."com/github/stunkymonkey/nautilus-open-any-terminal".terminal = "kitty";
  }];
systemd.services.simple-input-overlay = {
  description = "Simple Input Overlay Event & MPRIS Server";
  wantedBy = [ "multi-user.target" ];
  after = [ "network.target" "sound.target" ];

  path = with pkgs; [
    playerctl
    (python3.withPackages (ps: with ps; [
      websockets
      evdev
    ]))
  ];

  # Allow the service to speak to user-level D-Bus (Spotify/MPRIS)
  environment = {
    DBUS_SESSION_BUS_ADDRESS = "unix:path=/run/user/1000/bus";
    XDG_RUNTIME_DIR = "/run/user/1000";
  };

  serviceConfig = {
    Type = "simple";
    User = "haakez";
    SupplementaryGroups = [ "input" ];
    WorkingDirectory = "/home/haakez/obs-utils";
    ExecStart = "${pkgs.python3.withPackages (ps: with ps; [ websockets evdev ])}/bin/python3 /home/haakez/obs-utils/server.py";
    Restart = "always";
    RestartSec = 3;
  };
};
  # --- BOOT,HARDWARE ---
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub.theme = pkgs.minimal-grub-theme;

  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    useOSProber = true;
  };
  boot.kernelPackages = pkgs.linuxPackages_zen;
  boot.blacklistedKernelModules = [ "amdgpu" "radeon" ];
  boot.consoleLogLevel = 0;
  boot.kernelParams = [ "quiet" "udev.log_level=3" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  environment.localBinInPath = true;
  services.xserver.videoDrivers = ["nvidia"];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
  };
  fileSystems."/home/haakez/recordings" = {
    device = "/dev/nvme0n1p3";
    fsType = "ext4";
  };
programs.dconf.enable = true;
  # Custom Mouse Acceleration
  services.udev.extraHwdb = ''
    evdev:name:*
      LIBINPUT_ATTR_ACCEL_PROFILE_HINT=custom
      LIBINPUT_ATTR_ACCEL_POINTS_MOTION=0.000;0.079;0.159;0.274;0.393;0.512;0.632;0.804;0.985;1.167;1.348;1.529;1.711;1.892;2.074;2.255;2.436;2.618;2.799;2.981;3.355
      LIBINPUT_ATTR_ACCEL_STEP_MOTION=0.2031610269
  '';
   environment.etc."libinput/local-overrides.quirks".text = ''
     [Logitech G502 X PLUS Wireless]
     MatchName=*Logitech G502 X PLUS*
     AttrEventCode=-REL_WHEEL_HI_RES;-REL_HWHEEL_HI_RES;
   '';
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Sofia";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "bg_BG.UTF-8";
    LC_IDENTIFICATION = "bg_BG.UTF-8";
    LC_MEASUREMENT = "bg_BG.UTF-8";
    LC_MONETARY = "bg_BG.UTF-8";
    LC_NAME = "bg_BG.UTF-8";
    LC_NUMERIC = "bg_BG.UTF-8";
    LC_PAPER = "bg_BG.UTF-8";
    LC_TELEPHONE = "bg_BG.UTF-8";
    LC_TIME = "bg_BG.UTF-8";
  };

  services.xserver.xkb = {
    layout = "us,ua,ru";
    variant = "";
    options = "grp:alt_shift_toggle";
  };

  # --- CORE SERVICES,SYSTEM PROGRAMS ---
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd \"env QT_QPA_PLATFORMTHEME=qt6ct GTK_THEME=Graphite-Mono niri-session\"";
        user = "greeter";
      };
    };
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true; 
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };
  programs.obs-studio = {
  	enable=true;
  	package=(pkgs.obs-studio.override { cudaSupport = true; });
  	plugins = with pkgs.obs-studio-plugins; [
  		wlrobs
  		obs-pipewire-audio-capture
  		obs-vkcapture
  	];
  };
  
  programs.gamemode.enable = true;
  programs.niri.enable = true;
  programs.fish.enable = true;
  # --- ENVIRONMENT,USER ---
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    GTK_THEME = "Graphite-Mono";
    QT_QPA_PLATFORMTHEME = "qt6ct";
  };
  environment.sessionVariables = {
    QT_STYLE_OVERRIDE = "Breeze-Dark";
  };
  services.flatpak.enable = true;
  services.flatpak.remotes = [{
    name = "flathub";
    location = "https://flathub.org";
  }];
  services.flatpak.packages = [
    "flathub;org.vinegarhq.Sober"
  ];
  
  environment.systemPackages = with pkgs; [
      radmin-vpn-linux
      config.home-manager.users.haakez.gtk.theme.package
      git
      gcc
      gpp
      fish
      python3
      sushi
      eiciel
      nautilus-open-any-terminal
      (let
        thumbnailers = runCommand "nautilus-thumbnailers" {} ''
          mkdir -p "$out/share/thumbnailers"
          for pkg in ${ffmpegthumbnailer} ${evince}; do
            for file in "$pkg"/share/thumbnailers/*.thumbnailer; do
              sed -E "s@^(TryExec|Exec)=([a-z])@\1=$pkg/bin/\2@;s/ -f$//" "$file" \
                > "$out/share/thumbnailers/$(basename "$file")"
            done
          done
        '';
        imageConverter = stdenv.mkDerivation {
          pname = "nautilus-image-converter";
          version = "0.4.0";
          src = builtins.fetchGit {
            url = "https://gitlab.gnome.org/coreyberla/nautilus-image-converter.git";
            rev = "e643b6328fb14605db0c298b937d6bf583fbaa55";
            ref = "master";
          };
          nativeBuildInputs = [ meson ninja pkg-config gettext glib ];
          buildInputs = [ gtk4 nautilus ];
          postPatch = ''
            substituteInPlace po/fr.po --replace-fail 'charset=' 'charset=UTF-8'
            substituteInPlace meson.build \
              --replace-fail "libnautilus_extension.get_pkgconfig_variable('extensiondir')" "get_option('prefix') / 'lib/nautilus/extensions-4'"
            substituteInPlace src/nautilus-image-{rotator,resizer}.c \
              --replace-fail /usr/bin/convert "${imagemagick}/bin/convert"
          '';
        };
      in nautilus.overrideAttrs (old: {
        version = "50.5";
        src = fetchurl {
          url = "https://download.gnome.org/sources/nautilus/50/nautilus-50.5.tar.xz";
          hash = "sha256-hRL/YZxkBUYr58ZwCvlaUeMIYKsvJzqfl4xoGTfEctE=";
        };
        nativeBuildInputs = old.nativeBuildInputs ++ [ blueprint-compiler ];
        postPatch = (old.postPatch or "") + ''
          substituteInPlace src/resources/ui/nautilus-window.blp \
            --replace-fail 'max-sidebar-width: 240;' 'max-sidebar-width: 220;'
        '';
        postInstall = (old.postInstall or "") + ''
          ln -s ${nautilus-python}/lib/nautilus/extensions-4/*.so "$out/lib/nautilus/extensions-4/"
          ln -s ${imageConverter}/lib/nautilus/extensions-4/*.so "$out/lib/nautilus/extensions-4/"
          ln -s ${eiciel.nautilusExtension}/lib/nautilus/extensions-4/*.so "$out/lib/nautilus/extensions-4/"
        '';
        preFixup = old.preFixup + ''
          gappsWrapperArgs+=(
            --prefix XDG_DATA_DIRS : "${thumbnailers}/share"
            --prefix PYTHONPATH : "${lib.makeSearchPath python3.sitePackages [ python3.pkgs.pyxdg python3.pkgs.pycairo ]}"
            --prefix GI_TYPELIB_PATH : "$out/lib/girepository-1.0"
            --prefix PATH : "${lib.makeBinPath [ ghostscript imagemagick meld ]}"
          )
        '';
        buildInputs = old.buildInputs ++ [ gexiv2_0_16 libglycin libglycin-gtk4 ];
      }))
      bubblewrap
    ];

  nixpkgs.config.allowUnfree = true;

  users.users.haakez = {
    isNormalUser = true;
    description = "haakez";
    extraGroups = [ "networkmanager" "wheel" "input" ];
    shell = pkgs.fish;
  };
  fonts.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      jetbrains-mono
    ];

  system.stateVersion = "25.11"; 
}
