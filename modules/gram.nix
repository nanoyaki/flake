{ lib, config, ... }:

let
  inherit (lib) mkIf getExe mkEnableOption;
in

{
  flake-file.inputs.gram-extensions.url = "https://codeberg.org/niklaskorz/nix-gram-extensions/archive/main.tar.gz";

  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.gram ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.gram ];
  };

  modules.nixos.gram =
    { pkgs, config, ... }:

    {
      options.programs.gram.enable = (mkEnableOption "the gram editor") // {
        default = true;
      };

      config = mkIf config.programs.gram.enable {
        environment.systemPackages = with pkgs; [
          gram
          # This should be dev shell stuff
          vscode-json-languageserver
        ];

        environment.sessionVariables.EDITOR = getExe pkgs.gram;
      };
    };

  modules.nixos.nix =
    { pkgs, config, ... }:

    {
      config = mkIf (config.programs.gram.enable or false) {
        environment.systemPackages = with pkgs; [
          # This should be dev shell stuff
          nixd
          nixfmt
        ];

        environment.sessionVariables.GIT_EDITOR = "${getExe pkgs.gram} --wait";
      };
    };

  modules.nixos.sops =
    { pkgs, config, ... }:

    {
      config = mkIf (config.programs.gram.enable or false) {
        environment.sessionVariables.SOPS_EDITOR = "${getExe pkgs.gram} --wait";
      };
    };

  configurations.home."hana@himawari" = {
    imports = [ config.modules.home.zed ];
  };

  configurations.home."hana@shirayuri" = {
    imports = [ config.modules.home.zed ];
  };

  modules.home.zed = { pkgs, ... }: {
    programs.zed-editor = {
      enable = true;
      package = pkgs.gram;
      extensions = [ "nix" ];
      userSettings = {
        base_keymap = "VSCode";
        ui_font_size = 17;
        buffer_font_size = 16;

        disable_ai = true;
        agent = {
          button = false;
          model_parameters = [ ];
        };

        tab_size = 2;

        format_on_save = "on";
        languages.Nix.language_servers = [
          "nixd"
          "!nil"
        ];
        lsp.nixd.settings = {
          nixpkgs.expr = "import (builtins.getFlake (builtins.toString ./.)).inputs.nixpkgs { }";
          formatting.command = [ "nixfmt" ];

          options = {
            flake-parts.expr = "(builtins.getFlake (builtins.toString ./.)).debug.options or { options = {}; }";
            per-system.expr = "(builtins.getFlake (builtins.toString ./.)).currentSystem.options or { options = {}; }";
            nixos.expr = "let flake = builtins.getFlake (builtins.toString ./.); in builtins.head (builtins.attrValues flake.nixosConfigurations)";
            home-manager.expr = "let flake = builtins.getFlake (builtins.toString ./.); in builtins.head (builtins.attrValues flake.homeConfigurations)";
          };
          diagnostic.suppress = [ "sema-extra-with" ];
        };

        profiles.performance.settings.lsp.nixd.settings.options = {
          nixos.expr = "let flake = builtins.getFlake (builtins.toString ./.); inherit (flake.inputs.nixpkgs) lib; in builtins.foldl' (acc: cfg: lib.recursiveUpdate acc cfg.options) { } (builtins.attrValues flake.nixosConfigurations)";
          home-manager.expr = "let flake = builtins.getFlake (builtins.toString ./.); inherit (flake.inputs.nixpkgs) lib; in builtins.foldl' (acc: cfg: lib.recursiveUpdate acc cfg.options) { } (builtins.attrValues flake.homeConfigurations)";
        };
      };
    };
  };

  modules.home.noctalia =
    { lib, config, ... }:

    let
      inherit (lib) mkIf;
    in

    {
      config = mkIf (config.programs.gram.enable or false) {
        programs.zed-editor.userSettings.theme.light = "Noctalia Light Transparent";
        programs.zed-editor.userSettings.theme.dark = "Noctalia Dark Transparent";
      };
    };
}
