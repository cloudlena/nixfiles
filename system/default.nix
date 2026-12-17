{ lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disks.nix
    ./secure-boot.nix
  ];

  # Bootloader
  boot.loader.efi.canTouchEfiVariables = true;

  # Clean up temporary files
  boot.tmp.cleanOnBoot = true;

  # Networking
  networking = {
    networkmanager.enable = true;
    nftables.enable = true;
  };

  # Time zone
  time.timeZone = "Europe/Zurich";

  # Locale: Swiss formats, English language
  i18n = {
    defaultLocale = "de_CH.UTF-8";
    extraLocaleSettings.LC_MESSAGES = "en_US.UTF-8";
  };

  # Printing
  services.printing = {
    enable = true;
    drivers = [ pkgs.brlaser ];
    browsed.enable = false;
  };

  # Sound
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
  };

  security = {
    # Let PipeWire acquire realtime scheduling priority
    rtkit.enable = true;

    # Let Swaylock authenticate
    pam.services.swaylock = { };

    # Trusted Platform Module
    tpm2.enable = true;

    # Memory-safe sudo, executable only by wheel members
    sudo-rs = {
      enable = true;
      execWheelOnly = true;
    };
  };

  # Default font packages
  fonts.enableDefaultPackages = true;

  # Screen sharing
  xdg.portal.wlr.settings.screencast = {
    chooser_type = "simple";
    chooser_cmd = "${lib.getExe pkgs.slurp} -f 'Monitor: %o' -or";
  };

  # Swap
  zramSwap.enable = true;

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  # Containers
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  # Users
  users.users.lena = {
    isNormalUser = true;
    description = "Lena";
    extraGroups = [
      "wheel"
      "tss"
      "networkmanager"
      "dialout"
    ];
    initialPassword = "changeme";
  };
  users.defaultUserShell = pkgs.zsh;

  # Enable Flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Disable legacy channels in favor of Flakes
  nix.channel.enable = false;

  # Deduplicate the Nix store
  nix.optimise.automatic = true;

  programs = {
    # Shell
    zsh.enable = true;

    # Window manager
    mango.enable = true;

    # Settings store GTK apps and Home Manager write theme settings into
    dconf.enable = true;

    # Gaming
    steam.enable = true;

    # Nix store garbage collection
    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep 5";
      };
    };
  };

  services = {
    # Firmware updater
    fwupd.enable = true;

    # mDNS service
    avahi = {
      enable = true;
      nssmdns4 = true;
    };

    # Smart Card service
    pcscd.enable = true;

    # Secret store for the portal's Secret interface, unlocked at login
    gnome.gnome-keyring.enable = true;
  };

  system.stateVersion = "27.05";
}
