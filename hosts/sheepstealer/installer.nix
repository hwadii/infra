{
  pkgs,
  self,
  ...
}:

let
  diskoInstall = self.inputs.disko.packages.${pkgs.stdenv.hostPlatform.system}.disko-install;

  installScript = pkgs.writeShellApplication {
    name = "install-sheepstealer";
    runtimeInputs = [
      diskoInstall
      pkgs.jq
      pkgs.mkpasswd
      pkgs.util-linux
    ];
    text = ''
      set -euo pipefail

      disk="/dev/nvme0n1"

      if [[ $EUID -ne 0 ]]; then
        echo "Run this installer with sudo: sudo install-sheepstealer" >&2
        exit 1
      fi

      if [[ ! -b $disk ]]; then
        echo "Target disk $disk does not exist or is not a block device." >&2
        exit 1
      fi

      echo "WARNING: all data on $disk will be permanently erased."
      lsblk -o NAME,SIZE,MODEL,SERIAL,MOUNTPOINTS "$disk"
      read -r -p "Type $disk to confirm erasure: " confirmation
      if [[ $confirmation != "$disk" ]]; then
        echo "Confirmation did not match; nothing was changed." >&2
        exit 1
      fi

      while true; do
        read -r -s -p "New password for wadii: " password
        echo
        read -r -s -p "Repeat password: " password_check
        echo
        if [[ -z $password ]]; then
          echo "The password cannot be empty." >&2
        elif [[ $password != "$password_check" ]]; then
          echo "The passwords did not match." >&2
        else
          break
        fi
      done

      password_hash=$(printf '%s' "$password" | mkpasswd -m sha-512 --stdin)
      unset password password_check
      system_config=$(jq -n --arg hash "$password_hash" \
        '{users:{users:{wadii:{initialHashedPassword:$hash}}}}')
      unset password_hash

      echo
      echo "Installing sheepstealer. Disko will also ask for a new LUKS passphrase."
      "${diskoInstall}/bin/disko-install" \
        --flake "${self.outPath}#sheepstealer" \
        --disk main "$disk" \
        --write-efi-boot-entries \
        --system-config "$system_config"
      unset system_config

      echo
      echo "Installation complete. Remove the installer USB and reboot."
    '';
  };
in
{
  environment.systemPackages = [ installScript ];

  isoImage.edition = "sheepstealer";
  isoImage.configurationName = "Automated Installer";

  services.getty.helpLine = ''
    To install, run: sudo install-sheepstealer
    WARNING: this erases /dev/nvme0n1. The installer asks for confirmation.
    To set up a wireless connection, run: nmtui
  '';
}
