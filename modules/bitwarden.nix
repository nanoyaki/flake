{ lib, config, ... }:

let
  inherit (lib) mkEnableOption mkIf;
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.bitwarden ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.bitwarden ];
  };

  modules.nixos.bitwarden =
    { pkgs, config, ... }:

    {
      options.programs.bitwarden.enable = mkEnableOption "bitwarden" // {
        default = true;
      };

      config = mkIf config.programs.bitwarden.enable {
        environment.systemPackages = [ pkgs.bitwarden-desktop ];
      };
    };
}
