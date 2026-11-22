{ inputs, config, ... }:

{
  flake-file.inputs.disko.url = "github:nix-community/disko";

  configurations.nixos.kanokoyuri = {
    imports = [ inputs.disko.nixosModules.disko ];

    disko.devices.disk.main = {
      device = "/dev/sda";
      type = "disk";

      content = {
        type = "gpt";

        partitions.ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        partitions.root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };

  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.disks ];

    disko.devices.disk.main = {
      type = "disk";
      device = "/dev/disk/by-id/nvme-Micron_MTFDKCD1T0QFM-1BD1AABLA_23484542AA11";

      content.type = "gpt";
      content.partitions = {
        ESP = {
          type = "EF00";
          size = "1G";

          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        luks.size = "100%";
        luks.content = {
          type = "luks";
          name = "crypted";
          settings.allowDiscards = true;
          enrollFido2 = true;
          # Do not wait for recovery displaying and blocking formatting.
          enrollRecovery = false;
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.disks ];

    disko.devices.disk.main = {
      type = "disk";
      device = "/dev/disk/by-id/nvme-KIOXIA-EXCERIA_G2_SSD_14GA20FSK78S";

      content = {
        type = "gpt";

        partitions.ESP = {
          size = "500M";
          type = "EF00";

          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        partitions.luks = {
          size = "100%";
          content = {
            type = "luks";
            name = "crypted0";

            settings.allowDiscards = true;
            enrollFido2 = true;
            enrollRecovery = false;

            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };

    disko.devices.disk.data = {
      type = "disk";
      device = "/dev/disk/by-id/nvme-KIOXIA-EXCERIA_G2_SSD_X4VB3164KQBP";

      content = {
        type = "gpt";

        partitions.luks.size = "100%";
        partitions.luks.content = {
          type = "luks";
          name = "crypted1";

          settings.allowDiscards = true;
          enrollFido2 = true;
          enrollRecovery = false;

          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/mnt/data";
            mountOptions = [
              "nofail"
              "x-systemd.device-timeout=5s"
            ];
          };
        };
      };
    };

    disko.devices.disk.external = {
      type = "disk";
      device = "/dev/sdb";

      content = {
        type = "gpt";

        partitions.luks.size = "100%";
        partitions.luks.content = {
          type = "luks";
          name = "crypted2";

          settings.allowDiscards = true;
          enrollFido2 = true;
          enrollRecovery = false;

          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/mnt/external";
            mountOptions = [
              "nofail"
              "x-systemd.automount"
              "x-systemd.device-timeout=5s"
            ];
          };
        };
      };
    };
  };

  modules.nixos.disks = {
    imports = [ inputs.disko.nixosModules.disko ];

    services.fstrim.enable = true;
  };
}
