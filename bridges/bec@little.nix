{ inputs, ... }:
let
  username = "BEC";
  hostname = "little";
in
{
  flake.nixosModules."${username}@${hostname}" =
    { lib, pkgs, ... }:
    {
      users.users.${username} = {
        uid = 1010;
        isNormalUser = true;
        description = "William Jelgren (BEC)";
        initialHashedPassword = "$y$j9T$IvLcdFDsSxdh7NBcbTAkw.$tiCzZHT.X.oahzyMUY5VlHnitvGLZ8/YL7Vty4lXJn3";
        extraGroups = [
          "wheel" # Allows user to run `sudo`
          "networkmanager" # Allows network management
          "libvirtd" # Management of virtual machines
        ];
        openssh.authorizedKeys.keys = [ ];
      };

      hjem.clobberByDefault = true;
      hjem.users.${username} = lib.mkMerge [
        {
          enable = true;
          directory = "/home/${username}";
          user = username;
        }

        (import ../hjem/bec.nix { inherit inputs pkgs; })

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

          ".ssh"
          ".thunderbird"

          "Desktop"
          "Documents"
          "Downloads"
          "Music"
          "Pictures"
          "Projects"
          "Videos"
        ];

        files = [ ];
      };
    };
}
