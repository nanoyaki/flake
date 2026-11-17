{ lib, config, ... }@flake:

let
  inherit (lib)
    mkOption
    types
    mkIf
    mkEnableOption
    ;
in

{

  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.equibop ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.equibop ];
  };

  modules.nixos.equibop =
    { config, ... }:

    {
      imports = [ flake.config.modules.wrappers.equibop.install ];

      options.programs.equibop.enable = mkEnableOption "equibop" // {
        default = true;
      };

      config.environment.systemPackages = [ config.wrappers.equibop.wrapper ];
    };

  modules.wrappers.equibop =
    {
      wlib,
      pkgs,
      config,
      ...
    }@wrapper:

    let
      json = pkgs.formats.json { };
    in

    {
      imports = [ wlib.modules.default ];

      options = {
        settings = mkOption {
          type = types.submodule { freeformType = json.type; };
          default = { };
        };

        equicord.settings = mkOption {
          type = types.submodule {
            freeformType = json.type;
            options.plugins = mkOption {
              type = types.submodule {
                freeformType = json.type;
                options.enabled = mkOption {
                  type = types.bool;
                  default = true;
                };
              };
            };
          };
          default = { };
        };
      };

      config = {
        package = pkgs.equibop;

        settings = {
          # NixOS after all
          checkUpdates = false;
          notifyAboutUpdates = false;

          appBadge = false;
          arRPC = true;
          customTitleBar = false;
          disableMinSize = true;
          splashTheming = true;
          staticTitle = true;
          hardwareAcceleration = true;
          discordBranch = "stable";
        };

        equicord.settings.plugins = {
          FakeNitro = { };
          NoTrack = { };
        };

        constructFiles.generatedEquibopConfig = {
          relPath = "${config.binName}-settings.json";
          content = builtins.toJSON config.settings;
        };

        constructFiles.generatedEquicordConfig = {
          relPath = "cord-settings.json";
          content = builtins.toJSON config.equicord.settings;
        };

        runShell = [
          ''
            configHome="''${XDG_CONFIG_HOME:-$HOME/.config}/equibop"
            mkdir -p "$configHome/settings"
            ln -sfn ${config.constructFiles.generatedEquibopConfig.path} "$configHome/settings.json"
            ln -sfn ${config.constructFiles.generatedEquicordConfig.path} "$configHome/settings/settings.json"
          ''
        ];

        install.modules.nixos =
          { config, ... }:

          {
            config = wrapper.config.install.mkWrapperExtension "equibop-integrations" (_: {
              config = mkIf config.programs.niri.enable {
                # Avoid the tray, use workspaces instead
                settings.tray = false;
                settings.minimizeToTray = false;
              };
            });
          };
      };
    };
}
