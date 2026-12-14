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
            monitors = [
              {
                name = "eDP-1";
                width = 1920;
                height = 1080;
                refresh = 60.0;
                x = 0.0;
                y = 1440.0;
                scale = 1.0;
              }
              {
                # make = "GIGA-BYTE TECHNOLOGY CO., LTD.";
                model = "Gigabyte M32U";
                width = 2560;
                height = 1440;
                refresh = 120.0;
                x = 0.0;
                y = 0.0;
                scale = 1.0;
              }
            ];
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
