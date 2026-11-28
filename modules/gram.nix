{
  self,
  inputs,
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

    {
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

        extensions =
          (with self.legacyPackages.${pkgs.stdenv.hostPlatform.system}.gram-extensions; [
            nix
            typst
          ])
          ++ (with inputs.gram-extensions.packages.${pkgs.stdenv.hostPlatform.system}; [
            catppuccin-icons
          ]);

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
    };

  perSystem =
    { inputs', pkgs, ... }:

    {
      legacyPackages.gram-extensions.nix =
        inputs'.gram-extensions.packages.buildGramRustExtension
          (finalAttrs: {
            id = "nix";
            version = "0.1.5";

            src = pkgs.fetchFromGitHub {
              owner = "zed-extensions";
              repo = "nix";
              tag = "v${finalAttrs.version}";
              hash = "sha256-hKb4l+BDt0OrL9PuG2uLczS92iwE3FiDt8We6pSbjds=";
            };

            cargoHash = "sha256-F2LJb4rWo9BYxetaMD55vslXv6UTuuG4V1Mp0I7q6MA=";

            grammars.nix = pkgs.fetchFromGitHub {
              owner = "nix-community";
              repo = "tree-sitter-nix";
              rev = "0645c95c47b272f23d15c1e83446973401bd1a53";
              hash = "sha256-xbApZkIzNf4jrdhgqZlq5V8IaqlC7WOAGpyMCABk290=";
            };

            meta = {
              description = "Nix Zed Extension";
              homepage = "https://github.com/zed-extensions/nix";
              license = lib.licenses.mit;
              maintainers = with lib.maintainers; [ nanoyaki ];
            };
          });

      legacyPackages.gram-extensions.typst =
        inputs'.gram-extensions.packages.buildGramRustExtension
          (finalAttrs: {
            id = "typst";
            version = "0.2.2";

            src = pkgs.fetchFromGitHub {
              owner = "zed-extensions";
              repo = "typst";
              tag = "v${finalAttrs.version}";
              hash = "sha256-KQZe29q1JFOyc6BjRJNCLTopfTdD8O9m1P2R16F/9SM=";
            };

            cargoHash = "sha256-HtQzsHxyHEV7GlfFyj1xgNoN9YDkmtNeaIK2Rk4go98=";

            grammars.typst = pkgs.fetchFromGitHub {
              owner = "uben0";
              repo = "tree-sitter-typst";
              rev = "46cf4ded12ee974a70bf8457263b67ad7ee0379d";
              hash = "sha256-s/9R3DKA6dix6BkU4mGXaVggE4bnzOyu20T1wuqHQxk=";
            };

            meta = {
              description = "Typst Zed Extension";
              homepage = "https://github.com/zed-extensions/typst";
              license = lib.licenses.asl20;
              maintainers = with lib.maintainers; [ nanoyaki ];
            };
          });
    };
}
