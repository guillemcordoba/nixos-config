# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  pkgs-unstable,
  ...
}:

{
  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.supportedFilesystems = [ "ntfs" ];
  boot.loader.efi.canTouchEfiVariables = true;
  boot.binfmt.emulatedSystems = [
    "aarch64-linux"
    "armv7l-linux"
  ];

  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  virtualisation.docker.enable = true;
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };
  # virtualisation.podman.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Madrid";

  # Select internationalisation properties.
  i18n.defaultLocale = "ca_ES.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_ES.UTF-8";
    LC_IDENTIFICATION = "es_ES.UTF-8";
    LC_MEASUREMENT = "es_ES.UTF-8";
    LC_MONETARY = "es_ES.UTF-8";
    LC_NAME = "es_ES.UTF-8";
    LC_NUMERIC = "es_ES.UTF-8";
    LC_PAPER = "es_ES.UTF-8";
    LC_TELEPHONE = "es_ES.UTF-8";
    LC_TIME = "es_ES.UTF-8";
  };

  services.displayManager.gdm.enable = true;
  # Workaround for nixpkgs#528521: GDM 50 falls back to gnome-session if unset.
  services.displayManager.defaultSession = "niri";
  services.gnome.gnome-keyring.enable = true;

  services.xserver = {
    enable = true;
    # keyboard
    xkb = {
      layout = "es";
      variant = "cat";
    };
    # windowManager.qtile = {
    #   enable = true;
    #   extraPackages = python3Packages: with python3Packages; [ qtile-extras ];
    # };
  };

  # Configure console keymap
  console.keyMap = "es";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.guillem = {
    isNormalUser = true;
    description = "guillem";
    extraGroups = [
      "networkmanager"
      "wheel"
      "audio"
      "docker"
      "dialout"
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.pulseaudio = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages =
    (with pkgs; [
      #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
      wget
      xrandr
      autorandr
      alacritty
      cachix
      killall
      brightnessctl
      lf
      pavucontrol
      nil
      caddy
      appimage-run
      unzip
      xsel
      transmission_4-gtk
      zulu8
      nixfmt
      pass

      svelte-language-server
      # nodePackages."typescript-svelte-plugin"
      jdt-language-server
      just
      dua
      gh
      bluetui
      mold
    ])
    ++ [
      # The wrapper prepends alsa-lib to LD_LIBRARY_PATH, which every program
      # Claude launches inherits and loads ahead of its own dev shell's copy.
      (pkgs-unstable.claude-code.override { alsa-lib = pkgs-unstable.emptyDirectory; })
    ];

  xdg.portal.enable = true;
  xdg.portal.config.common.default = "*";
  xdg.portal.config.niri.default = [
    "gnome"
    "gtk"
  ];
  xdg.portal.config.niri."org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
  xdg.portal.config.niri."org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
  xdg.portal.xdgOpenUsePortal = true;

  xdg.portal.extraPortals = [
    pkgs.xdg-desktop-portal-gtk
    pkgs.xdg-desktop-portal-gnome
    pkgs.xdg-desktop-portal-wlr
  ];
  environment.pathsToLink = [
    "/share/xdg-desktop-portal"
    "/share/applications"
  ];
  programs.xwayland.enable = true;
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.sessionVariables.ELECTRON_OZONE_PLATFORM_HINT = "wayland";
  environment.sessionVariables.XDG_CURRENT_DESKTOP = "gnome";
  environment.sessionVariables.XDG_SESSION_TYPE = "wayland";

  # Zoom looks for xdg-desktop-portal at hardcoded FHS paths
  systemd.tmpfiles.rules = [
    "L+ /usr/libexec/xdg-desktop-portal - - - - ${pkgs.xdg-desktop-portal}/libexec/xdg-desktop-portal"
  ];

  # sound.enable = true;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;
  };

  # bluetooth CLI
  # Example:
  # $ bluetoothctl
  # [bluetooth] # power on
  # [bluetooth] # agent on
  # [bluetooth] # default-agent
  # [bluetooth] # scan on
  # ...put device in pairing mode and wait [hex-address] to appear here...
  # [bluetooth] # pair [hex-address]
  # [bluetooth] # connect [hex-address]
  services.blueman.enable = true;

  hardware = {
    enableAllFirmware = true;

    # pulseaudio = {
    #   enable = true;
    #   support32Bit = true;
    #   package = pkgs.pulseaudioFull;
    # };

    graphics = {
      enable = true;
      enable32Bit = true;
    };

    bluetooth = {
      enable = true; # enables support for Bluetooth
      powerOnBoot = true; # powers up the default Bluetooth controller on boot
    };
  };

  programs.gnupg = {
    agent = {
      enable = true;
      enableExtraSocket = true;
      pinentryPackage = pkgs.pinentry-qt;
    };
  };
  programs.browserpass.enable = true;

  # 1Password CLI (`op`) and desktop GUI. The polkit policy owner is
  # required for system authentication, browser unlock, and the SSH agent.
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "guillem" ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.droid-sans-mono
    noto-fonts
    sil-padauk
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  # Lets the machines reach each other from any network, e.g. the thinkpad
  # doing its Rust work on the workstation over SSH.
  services.tailscale.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    ipv4 = true;
    ipv6 = true;
    openFirewall = true;
    publish = {
      enable = true;
      addresses = true;
      workstation = true;
      userServices = true;
    };
  };

  services.upower.enable = true;

  services.udev.packages = with pkgs; [
    vial
    via
  ];

  # services.flatpak.enable = true;

  # services.transmission = {
  #   enable = true;
  #   openFirewall = true; #Open firewall for RPC
  #   openRPCPort = true; #Open firewall for RPC
  #   user = "transmission";
  #   group = "transmission";
  # };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Personal dev machine: disable the firewall entirely. This also removes the
  # strict reverse-path filter, which otherwise drops same-host packets sent to
  # this machine's own LAN IP (e.g. two local p2p nodes dialing each other's
  # iroh UDP port at 192.168.x.x — the looped-back packet arrives via `lo` but
  # the source is routable via the ethernet interface, so strict rpfilter drops
  # it in mangle PREROUTING). With the firewall off, that path is unfiltered.
  networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11"; # Did you read the comment?

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      trusted-users = [
        "root"
        "guillem"
      ];
    };
  };
}
