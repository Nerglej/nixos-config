{ inputs, ... }:
let
  username = "optowij";
  hostname = "little";
in
{
  flake.nixosModules."${username}@${hostname}" =
    { lib, pkgs, ... }:
    {
      users.users.${username} = {
        uid = 1001;
        isNormalUser = true;
        description = "William (Optoceutics)";
        initialHashedPassword = "$6$jgX3WhhNPUW5A371$1u4EI8SW7wIngT5ZxsBw74ITviClPEt59G4ehhK2ZR8Ggak6slWeyn2eeztahUhy8JzyHCRa7y4VztACpk8o20";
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
