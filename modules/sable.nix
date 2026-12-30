{
  self,
  withSystem,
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

  flake.overlays.sable =
    final: prev:
    withSystem prev.stdenv.hostPlatform.system (
      { inputs', ... }:

      {
        sable-unwrapped = inputs'.sable.packages.sable-unwrapped.overrideAttrs (
          finalAttrs: _prevAttrs: {
            cargoDeps = final.rustPlatform.fetchCargoVendor {
              inherit (finalAttrs) src;
              hash = "sha256-Kf6zlZxaDHaon6ATtNjy+mGN/MTWUFGLbx92yqOuMnw=";
            };
          }
        );
      }
    );
}
