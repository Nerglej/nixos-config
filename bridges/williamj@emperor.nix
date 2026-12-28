{ inputs, ... }:
let
  username = "williamj";
  hostname = "emperor";
in
{
  flake.nixosModules."${username}@${hostname}" =
    { lib, pkgs, ... }:
    {
      users.users.${username} = {
        uid = 1000;
        isNormalUser = true;
        description = "William Jelgren";
        initialHashedPassword = "$y$j9T$e4soPqGmnntfbeOXmNS/s.$H/4rBBNkeomWR6xN0bzBWy5cJwF3M1CAM0MgvPHboZ6";
        extraGroups = [
          "wheel" # Allows user to run `sudo`
          "networkmanager" # Allows network management
          "libvirtd" # Management of virtual machines
          "video" # Allows access to e.g. webcams
          "input" # Full control over `/dev/input`
        ];
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEcFiqvHVZuxrbmbE8QKk4qLhrcM3A2sRxVSlGjQVayS williamj@little"
        ];
      };

      hjem.clobberByDefault = true;
      hjem.users.${username} = lib.mkMerge [
        {
          enable = true;
          directory = "/home/${username}";
          user = username;
        }

        (import ../hjem/wil.nix { inherit inputs pkgs; })

        {
          wil.obs.enable = true;
          wil.obs.cuda.enable = true;
        }

        {
          wil.compositor.mango = {
            enable = true;
            monitors = import ../hosts/${hostname}/monitors.nix;
          };
        }
      ];

      preservation.preserveAt."/persistent".users.${username} = {
        directories = [
          ".cache"
          ".config"
          ".local"

          ".mozilla"
          ".ssh"
          ".steam"
          ".thunderbird"
          ".var" # flatpacks

          "Desktop"
          "Documents"
          "Downloads"
          "Music"
          "Pictures"
          "Projects"
          "Public"
          "Templates"
          "Videos"
        ];

        files = [ ];
      };

      services.borgbackup.jobs."${username}-${hostname}" =
        let
          home = "/home/${username}";
        in
        {
          user = username;
          paths = [
            "${home}/Desktop"
            "${home}/Documents"
            "${home}/Downloads"
            "${home}/Music"
            "${home}/Pictures"
            "${home}/Public"
            "${home}/Templates"
            "${home}/Videos"

            "${home}/.password-store"
            "${home}/.ssh"
            "${home}/.vim"

            "${home}/.config/projectdirs"
          ];
          exclude = [
            "*/.git"
            "*/node_modules"
          ];

          repo = "/var/lib/borgbackup/${username}";
          encryption.mode = "none";

          startAt = "weekly";
        };
    };
}
