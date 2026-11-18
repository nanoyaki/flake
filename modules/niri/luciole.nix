{
  inputs,
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf;
in

{
  flake-file.inputs.luciole.url = "github:noctalia-dev/luciole";

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.luciole ];
  };

  modules.nixos.luciole = { pkgs, config, ... }: {
    imports = [ inputs.luciole.nixosModules.default ];
    nixpkgs.overlays = [ inputs.luciole.overlays.default ];

    programs.luciole.enable = true;
    programs.luciole.package = pkgs.luciole;

    xdg.portal.config = mkIf config.xdg.portal.enable {

    };
  };

}
