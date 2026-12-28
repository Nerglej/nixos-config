{ inputs, ... }:
import ./common.nix { inherit inputs; } {
  username = "williamj";
  hostname = "emperor";
  uid = 1000;
  description = "William Jelgren";
  hashedPassword = "$y$j9T$e4soPqGmnntfbeOXmNS/s.$H/4rBBNkeomWR6xN0bzBWy5cJwF3M1CAM0MgvPHboZ6";
  profile = ../hjem/wil.nix;

  extraGroups = [
    "wheel" # Allows user to run `sudo`
    "networkmanager" # Allows network management
    "libvirtd" # Management of virtual machines
    "video" # Allows access to e.g. webcams
    "input" # Full control over `/dev/input`
  ];

  authorizedKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEcFiqvHVZuxrbmbE8QKk4qLhrcM3A2sRxVSlGjQVayS williamj@little"
  ];

  hjem = {
    wil.obs.enable = true;
    wil.obs.cuda.enable = true;
  };

  persist = with import ./persist.nix; [
    appState
    xdgDirs

    ".local"
    ".ssh"
    ".steam"
    ".thunderbird"
    ".var" # flatpacks

    "Public"
    "Templates"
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
