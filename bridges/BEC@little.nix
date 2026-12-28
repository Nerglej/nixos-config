{ inputs, ... }:
import ./common.nix { inherit inputs; } {
  username = "BEC";
  hostname = "little";
  uid = 1010;
  description = "William Jelgren (BEC)";
  hashedPassword = "$y$j9T$IvLcdFDsSxdh7NBcbTAkw.$tiCzZHT.X.oahzyMUY5VlHnitvGLZ8/YL7Vty4lXJn3";
  profile = ../hjem/bec.nix;

  extraGroups = [
    "wheel" # Allows user to run `sudo`
    "networkmanager" # Allows network management
    "libvirtd" # Management of virtual machines
  ];

  persist = with import ./persist.nix; [
    appState
    xdgDirs

    ".ssh"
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
