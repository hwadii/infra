# In-memory NixOS installer used to convert the Hetzner VPS from
# Ubuntu to NixOS without console access.
#
# Build the kexec bundle (on the VPS itself, natively):
#   nix build .#nixosConfigurations.stormcloud-installer.config.system.build.kexecTree
#
# Then, from the running system:
#   sudo apt install kexec-tools
#   sudo ./result/kexec-boot
#
# The installer runs from RAM, exposes sshd as root with our keys,
# and has everything needed for `disko` + `nixos-install --flake`.
{ modulesPath, pkgs, ... }:

{
  imports = [ (modulesPath + "/installer/netboot/netboot.nix") ];

  # Hetzner serial console, also visible from their VNC console.
  boot.kernelParams = [ "console=ttyS0" ];

  # Networking: DHCP for IPv4, static IPv6 (same as production).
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

  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "prohibit-password";
  };

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGdNFG58u5AIrMVNpUE3k7bSul6ZdF2zjhj2WNPOy/qR wadii@caraxes"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHexbfPWzgZ4/BVX92+TB39vF85hJnldH+cD+BG9FBo5 wadii@caraxes-win"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFcg/G70iXY1kStTEt+gjLgkUTAXc1AG8oVdGZBprX9O wadii@silverwing"
  ];

  # If ssh is unreachable, the Hetzner VNC console drops into a
  # root shell directly.
  services.getty.autologinUser = "root";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  environment.systemPackages = with pkgs; [
    git
    disko
    nixos-install-tools
  ];

  system.stateVersion = "26.11";
}
