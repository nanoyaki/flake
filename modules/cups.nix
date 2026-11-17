{ config, ... }:

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.cups ];

    nixpkgs.allowUnfreePkgNames = [ "samsung-unified-linux-driver" ];
  };

  modules.nixos.cups =
    { pkgs, ... }:

    {
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };

      services.ipp-usb.enable = true;

      services.printing = {
        enable = true;
        drivers = with pkgs; [
          cups-filters
          cups-browsed
          samsung-unified-linux-driver_1_00_37
        ];
      };
    };
}
