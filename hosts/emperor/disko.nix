{
  disko.devices = {
    disk.main = {
      type = "disk";
      device = "/dev/disk/by-id/nvme-WD_BLACK_SN750_SE_1TB_21457H801955";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            uuid = "498590c6-ca85-4c7c-8c91-864f8a273e1c";
            label = "EFI";
            type = "EF00";
            size = "512M";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [
                "fmask=0077"
                "dmask=0077"
              ];
            };
          };

          root = {
            uuid = "3cdb25b8-6a91-48af-b3b1-9076a1b1a18d";
            label = "root";
            end = "-16G"; # everything except the swap at the end
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };

          swap = {
            uuid = "ed260059-f8bb-4b7d-9e7c-8039cdaa929f";
            size = "100%"; # the rest of the disk
            content.type = "swap";
          };
        };
      };
    };
  };
}
