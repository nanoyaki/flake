{ lib, config, ... }:

let
  inherit (lib) mkEnableOption;
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.matrix-client ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.matrix-client ];
  };

  modules.nixos.matrix-client = { pkgs, ... }: {
    options.programs.fluffychat.enable = mkEnableOption "fluffychat" // {
      default = true;
    };

    config.environment.systemPackages = [ pkgs.fluffychat ];
  };
}
