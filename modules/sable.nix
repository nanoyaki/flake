{
  self,
  lib,
  config,
  ...
}:

let
  inherit (lib) mkEnableOption;
in

{
  flake-file.inputs.sable.url = "https://git.sable.moe/SableClient/sable-next/archive/main.tar.gz";

  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.sable ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.sable ];
  };

  modules.nixos.sable =
    { pkgs, ... }:

    {
      options.programs.sable.enable = mkEnableOption "sable" // {
        default = true;
      };

      config.nixpkgs.overlays = [ self.overlays.sable ];
      config.environment.systemPackages = [ pkgs.sable-desktop ];
    };

  overlays.sable = { inputs', ... }: { inherit (inputs'.sable.packages) sable-desktop; };
}
