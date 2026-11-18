{ lib, config, ... }:

let
  inherit (lib) mkEnableOption mkIf;
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.fastfetch ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.fastfetch ];
  };

  modules.nixos.fastfetch =
    { pkgs, config, ... }:

    {
      options.programs.fastfetch.enable = mkEnableOption "fastfetch" // {
        default = true;
      };

      config = mkIf config.programs.fastfetch.enable {
        environment.systemPackages = [ pkgs.fastfetch ];
      };
    };
}
