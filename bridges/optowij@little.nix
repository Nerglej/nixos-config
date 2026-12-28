{ inputs, ... }:
import ./common.nix { inherit inputs; } {
  username = "optowij";
  hostname = "little";
  uid = 1001;
  description = "William (Optoceutics)";
  hashedPassword = "$6$jgX3WhhNPUW5A371$1u4EI8SW7wIngT5ZxsBw74ITviClPEt59G4ehhK2ZR8Ggak6slWeyn2eeztahUhy8JzyHCRa7y4VztACpk8o20";
  profile = ../hjem/opto.nix;

  extraGroups = [
    "networkmanager" # Allows network management
    "libvirtd" # Management of virtual machines
    "adbusers" # ADB access for non-privileged users
  ];

  persist = with import ./persist.nix; [
    appState
    xdgDirs

    ".local"
    ".ssh"
    ".thunderbird"
  ];

  backup.paths = [
    "Desktop"
    "Documents"
    "Downloads"
    "Music"
    "Pictures"
    "Public"
    "Videos"

    ".ssh"

    ".config/projectdirs"
  ];
}
