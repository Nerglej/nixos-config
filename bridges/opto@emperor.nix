{ inputs, ... }:
let
  username = "opto";
  hostname = "emperor";
in
{
  flake.nixosModules."${username}@${hostname}" =
    { lib, pkgs, ... }:
    {
      users.users.${username} = {
        uid = 1001;
        isNormalUser = true;
        description = "William (Optoceutics)";
        initialHashedPassword = "$y$j9T$9AMC8EtJxaO6yipaFH5jn1$Z3LJQ79j5f6coazx9is2QunZ8swE8Jx5e6acCrAt6N5";
        extraGroups = [
          "networkmanager" # Allows network management
          "libvirtd" # Management of virtual machines
          "adbusers" # ADB access for non-privileged users
        ];
      };

      hjem.clobberByDefault = true;
      hjem.users.${username} = lib.mkMerge [
        {
          enable = true;
          directory = "/home/${username}";
          user = username;
        }

        (import ../hjem/opto.nix { inherit inputs pkgs; })

        {
          wil.compositor.mango = {
            enable = true;
            monitors = import ../hosts/${hostname}/monitors.nix;
          };
        }
      ];
    };
}
