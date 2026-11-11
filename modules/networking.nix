{ config, ... }:

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.networking ];

    networking.hostId = "bfff451b";
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.networking ];

    networking.hostId = "57ced6bb";
  };

  configurations.nixos.kanokoyuri = _: {
    imports = [ config.modules.nixos.networking ];

    networking = {
      hostId = "69804090";

      useDHCP = false;
      dhcpcd.enable = false;
      networkmanager.enable = false;
      useNetworkd = true;
    };

    systemd.network.networks."10-disable-wifi" = {
      matchConfig.Name = "wifi0";
      linkConfig.ActivationPolicy = "always-down";
    };

    systemd.network.links."10-wifi" = {
      matchConfig.Path = "pci-0000:02:00.0";
      matchConfig.Driver = "rtw88_8821ce";

      linkConfig.Name = "wifi0";
    };

    systemd.network.links."10-wan" = {
      matchConfig.Path = "pci-0000:01:00.0";
      matchConfig.Driver = "r8169";

      linkConfig.Name = "wan0";
    };

    systemd.network.networks."10-wan" = {
      matchConfig.Name = "wan0";

      address = [
        "10.0.0.9/24"
        "fd17:a170:7ac1::3/64"
      ];
      routes = [
        { Gateway = "10.0.0.1"; }
        { Gateway = "fe80::1"; }
      ];

      networkConfig.DHCP = "no";
      linkConfig.RequiredForOnline = "routable";
    };
  };

  modules.nixos.networking =
    { lib, ... }:

    let
      inherit (lib) mkDefault;
    in

    {
      networking = {
        nftables.enable = true;
        firewall.enable = true;

        enableIPv6 = true;
        useDHCP = mkDefault true;
        networkmanager.enable = mkDefault true;

        nameservers = mkDefault [
          "9.9.9.9"
          "2620:fe::fe"
          "149.112.112.112"
          "2620:fe::9"
          "1.1.1.1"
          "2606:4700:4700::1111"
          "1.0.0.1"
          "2606:4700:4700::1001"
        ];
      };
    };
}
