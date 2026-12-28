{ inputs, ... }:
import ./common.nix { inherit inputs; } {
  username = "opto";
  hostname = "emperor";
  uid = 1001;
  description = "William (Optoceutics)";
  hashedPassword = "$y$j9T$9AMC8EtJxaO6yipaFH5jn1$Z3LJQ79j5f6coazx9is2QunZ8swE8Jx5e6acCrAt6N5";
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
