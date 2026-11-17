{ lib, config, ... }:

let
  inherit (lib) mkEnableOption;
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.signal ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.signal ];
  };

  modules.nixos.signal =
    { pkgs, ... }:

    {
      options.programs.signal.enable = mkEnableOption "signal" // {
        default = true;
      };

      config.environment.systemPackages = [ pkgs.signal-desktop ];
    };
}
