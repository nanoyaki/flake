{
  inputs,
  lib,
  config,
  ...
}:

let
  inherit (lib) mkEnableOption mkIf;
in

{
  flake-file.inputs.helium.url = "https://github.com/schembriaiden/helium-browser-nix-flake/archive/refs/heads/main.tar.gz";

  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.helium ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.helium ];
  };

  modules.nixos.helium =
    { pkgs, config, ... }:

    {
      options.programs.helium.enable = mkEnableOption "helium" // {
        default = true;
      };

      config = mkIf config.programs.helium.enable {
        nixpkgs.overlays = [ inputs.helium.overlays.default ];

        environment.systemPackages = [ pkgs.helium ];
        environment.sessionVariables.BROWSER = pkgs.helium.meta.mainProgram;

        xdg.mime.defaultApplications = {
          "text/html" = "helium.desktop";
          "application/pdf" = "helium.desktop";
          "application/xhtml+xml" = "helium.desktop";
          "x-scheme-handler/http" = "helium.desktop";
          "x-scheme-handler/https" = "helium.desktop";
        };
      };
    };
}
