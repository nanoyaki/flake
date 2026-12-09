{
  self,
  inputs,
  withSystem,
  lib,
  config,
  ...
}@flake:

let
  inherit (lib)
    mkIf
    getExe
    mkEnableOption
    mkOption
    types
    mkMerge
    ;
in

{
  flake-file.inputs.gram-extensions = {
    url = "git+https://codeberg.org/niklaskorz/nix-gram-extensions.git";
    inputs.nixpkgs.autoFollow = false;
  };

  flake-file.inputs.qml-niri.url = "github:imiric/qml-niri/main";

  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.gram ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.gram ];
  };

  modules.nixos.gram =
    { config, ... }:

    {
      imports = [ flake.config.modules.wrappers.gram.install ];

      options.programs.gram.enable = (mkEnableOption "the gram editor") // {
        default = true;
      };

      config = mkIf config.programs.gram.enable {
        environment.systemPackages = [ config.wrappers.gram.wrapper ];
        environment.sessionVariables.EDITOR = getExe config.wrappers.gram.wrapper;
      };
    };

  modules.nixos.git =
    { config, ... }:

    {
      config = mkIf (config.programs.gram.enable or false) {
        environment.sessionVariables.GIT_EDITOR = "${getExe config.wrappers.gram.wrapper} --wait";
      };
    };

  modules.wrappers.gram =
    {
      wlib,
      pkgs,
      config,
      ...
    }@wrapper:

    withSystem pkgs.stdenv.hostPlatform.system (system: {
      imports = [ wlib.modules.default ];

      options = {
        mutable = mkOption {
          type = types.bool;
          default = true;
        };

        extensions = mkOption {
          type = types.listOf types.package;
          default = [ ];
        };

        settings = mkOption {
          type = types.submodule { freeformType = types.json; };
          default = { };
        };
      };

      config = {
        settings = {
          base_keymap = "VSCode";
          ui_font_size = 17;
          buffer_font_size = 16;
          tab_size = 2;
          soft_wrap = "editor_width";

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

          profiles.performance.lsp.nixd.settings.options = {
            nixos.expr = "let flake = builtins.getFlake (builtins.toString ./.); inherit (flake.inputs.nixpkgs) lib; in builtins.foldl' (acc: cfg: lib.recursiveUpdate acc cfg.options) { } (builtins.attrValues flake.nixosConfigurations)";
            home-manager.expr = "let flake = builtins.getFlake (builtins.toString ./.); inherit (flake.inputs.nixpkgs) lib; in builtins.foldl' (acc: cfg: lib.recursiveUpdate acc cfg.options) { } (builtins.attrValues flake.homeConfigurations)";
          };

          icon_theme = {
            mode = "system";
            light = "Catppuccin Mocha";
            dark = "Catppuccin Mocha";
          };
        };

        extensions = with system.inputs'.gram-extensions.packages; [
          catppuccin-icons
          typst
        ];

        package = pkgs.gram;

        env = mkMerge [
          {
            GRAM_SYSTEM_EXTENSIONS_DIR =
              inputs.gram-extensions.packages.${pkgs.stdenv.hostPlatform.system}.linkGramExtensions
                config.extensions;
          }
          (mkIf (!config.mutable) {
            XDG_CONFIG_HOME = "${placeholder "out"}/config";
          })
        ];

        constructFiles.generatedConfig = {
          content = builtins.toJSON config.settings;
          relPath = "config/gram/settings.jsonc";
        };

        runShell = mkIf config.mutable [
          "cp -f ${config.constructFiles.generatedConfig.path} \"\${XDG_CONFIG_HOME:-$HOME/.config}/gram/settings.jsonc\""
        ];

        runtimePkgs = with pkgs; [
          vscode-json-languageserver
          package-version-server
          bash-language-server
          nixd
          nixfmt
        ];

        install.modules.nixos =
          { config, ... }:

          {
            config = wrapper.config.install.mkWrapperExtension "gram-integrations" (_: {
              config = mkIf config.programs.noctalia.enable {
                settings.theme.light = "Noctalia Light";
                settings.theme.dark = "Noctalia Dark";
              };
            });
          };

        meta.maintainers = [ lib.maintainers.nanoyaki ];
      };
    });
}
