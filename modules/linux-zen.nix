# { config, ... }:

{
  modules.nixos.linux-zen =
    { pkgs, ... }:

    {
      boot.kernelPackages = pkgs.linuxPackages_zen;
    };
}
