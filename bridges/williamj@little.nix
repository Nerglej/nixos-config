{ inputs, ... }:
import ./common.nix { inherit inputs; } {
  username = "williamj";
  hostname = "little";
  uid = 1000;
  description = "William Jelgren";
  hashedPassword = "$y$j9T$fPpXS6E5PNBovyjWxU8hL.$R.Yk8esUJuCR333nL8JmvXPiZawKizyYp8dXU9r6DD1";
  profile = ../hjem/wil.nix;

  extraGroups = [
    "wheel" # Allows user to run `sudo`
    "networkmanager" # Allows network management
    "libvirtd" # Management of virtual machines
  ];

  authorizedKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIElU3Z+2DyeacMQmnMsLoqciaKboKddIwv/LYrWbL2K5 williamj@emperor"
  ];

  persist = with import ./persist.nix; [
    appState
    xdgDirs

    ".local"
    ".ssh"
    ".steam"
    ".thunderbird"

    "Zealand"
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
