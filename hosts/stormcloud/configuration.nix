# stormcloud: Hetzner Cloud aarch64 VPS (Helsinki)
# Services: miniflux, wallabag, calibre-web, caddy

{ config, lib, pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./disk-config.nix
    ./services
  ];

  nix.settings.trusted-users = [
    "wadii"
    "root"
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.bootCounting.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "stormcloud";

  # Set your time zone.
  time.timeZone = "Europe/Paris";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Hetzner Cloud networking: DHCP for IPv4, static IPv6.
  networking.useDHCP = false;
  systemd.network.enable = true;
  systemd.network.networks."10-eth0" = {
    matchConfig.Name = "e*";
    address = [ "2a01:4f9:c011:b97e::1/64" ];
    routes = [
      {
        Destination = "::/0";
        Gateway = "fe80::1";
        GatewayOnLink = true;
      }
    ];
    dns = [
      "2a01:4ff:ff00::add:2"
      "2a01:4ff:ff00::add:1"
    ];
    networkConfig = {
      DHCP = "yes";
      IPv6AcceptRA = false;
    };
  };

  users.mutableUsers = false;
  security.sudo.wheelNeedsPassword = false;
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.wadii = {
    isNormalUser = true;
    description = "Wadii Hajji";
    extraGroups = [
      "wheel"
      "docker"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGdNFG58u5AIrMVNpUE3k7bSul6ZdF2zjhj2WNPOy/qR wadii@caraxes"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHexbfPWzgZ4/BVX92+TB39vF85hJnldH+cD+BG9FBo5 wadii@caraxes-win"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFcg/G70iXY1kStTEt+gjLgkUTAXc1AG8oVdGZBprX9O wadii@silverwing"
    ];
    hashedPassword = "$6$I4muGA8GIitwrD1N$fJiRKsHwifQoQ9W8L84kNW7xW1nfP1Lt0HbGrlQJGRsFdPI19kn0azlITxL6hOVU1nz/chMhEnpVFiHT4Ogwm.";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    git
    neovim
    wget
    curl
  ];

  # Hetzner Cloud uses QEMU/KVM: expose guest info (used for
  # graceful shutdowns from the console, etc).
  services.qemuGuest.enable = true;

  # Join the tailnet (SSH access to the VPS even if DNS/firewall is
  # broken during maintenance). Login is interactive on first boot.
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
    settings.KbdInteractiveAuthentication = false;
    settings.AllowAgentForwarding = true;
  };

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [
    22
    80
    443
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s fine and recommended to leave
  # this value at the release version of the first install of this system.
  system.stateVersion = "26.11";
}
