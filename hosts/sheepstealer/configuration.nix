# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./disk-config.nix
  ];

  # Bootloader.
  boot.loader = {
    systemd-boot = {
      enable = true;
      editor = false;
      configurationLimit = 10;
    };
    efi.canTouchEfiVariables = true;
  };

  networking.hostName = "sheepstealer"; # Define your hostname.

  # Configure network proxy if necessary
  hardware.graphics = {
    enable = true;
  };

  # Core Ultra Series 3 (Panther Lake) graphics use the xe kernel driver.
  hardware.intelgpu.driver = "xe";

  programs.steam.enable = true;

  # Suspend on lid close, then hibernate after 2h on battery (swapfile in
  # disk-config.nix).
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend";
  };
  systemd.sleep.settings.Sleep.HibernateDelaySec = "2h";

  # Enable networking
  networking.networkmanager.enable = true;

  # Intel Wi-Fi needs the iwlwifi firmware in addition to the kernel module.
  hardware.enableRedistributableFirmware = true;

  hardware.bluetooth.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Paris";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "compose:ralt";
  };

  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;
  programs.kde-pim.enable = false;
  services.orca.enable = false;

  xdg.directories.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.wadii = {
    isNormalUser = true;
    description = "Wadii Hajji";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGdNFG58u5AIrMVNpUE3k7bSul6ZdF2zjhj2WNPOy/qR wadii@caraxes"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFcg/G70iXY1kStTEt+gjLgkUTAXc1AG8oVdGZBprX9O wadii@silverwing"
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    neovim
    wget
    curl
    fish
    man-pages
    adwaita-icon-theme
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  programs.ssh.hosts = {
    exondation = {
      order = 100;
      User = "wadii";
      HostName = "65.108.216.101";
      ForwardAgent = true;
    };
    github = {
      order = 200;
      HostName = "github.com";
      User = "git";
      ForwardAgent = true;
    };
    balerion = {
      order = 300;
      User = "wadii";
      ForwardAgent = true;
    };
    caraxes = {
      order = 400;
      User = "wadii";
      ForwardAgent = true;
    };
    "*" = {
      order = 2000;
      AddKeysToAgent = true;
      IdentitiesOnly = true;
      IdentityFile = "~/.ssh/sheepstealer";
    };
  };

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  services.tailscale.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  security.rtkit.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  virtualisation.docker.enable = true;

  documentation = {
    dev.enable = true;
    man.cache.enable = true;
    nixos.includeAllModules = true;
  };

  fonts.enableDefaultPackages = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.11"; # Did you read the comment?
}
