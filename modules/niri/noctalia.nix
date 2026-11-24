{
  lib,
  withSystem,
  config,
  ...
}@flake:

let
  inherit (lib)
    optionalAttrs
    mkMerge
    mkIf
    genAttrs'
    types
    mkOption
    attrsToList
    mkForce
    sort
    mkOverride
    getExe'
    removePrefix
    ;
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.noctalia ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.noctalia ];
  };

  modules.nixos.noctalia =
    { config, ... }:

    {
      imports = [ flake.config.modules.wrappers.noctalia.install ];

      programs.noctalia = {
        enable = true;
        package = config.wrappers.noctalia.wrapper;
        recommendedServices.enable = true;
        systemd.enable = true;
      };

      services.displayManager.noctalia-greeter = {
        enable = true;

        settings.cursor.size = 32;
        settings.keyboard.layout = "de";

        cursorTheme = {
          package = withSystem config.nixpkgs.hostPlatform.system ({ config, ... }: config.packages.cursor);
          name = "Wii-Pointer-P1";
        };
      };
    };

  # Sadly this requires IFDs
  modules.wrappers.noctalia =
    {
      wlib,
      pkgs,
      config,
      ...
    }@wrapper:

    let
      wallpapers = pkgs.linkFarm "wallpapers" (
        withSystem pkgs.stdenv.hostPlatform.system (
          { config, ... }:

          (map (wallpaper: {
            # silly to assume it's png lol
            name = "${removePrefix "wallpaper" wallpaper.name}.png";
            path = wallpaper.value;
          }) (attrsToList config.legacyPackages.wallpapers))
        )
      );
    in

    {
      imports = [ wlib.wrapperModules.noctalia ];

      options.monitors = mkOption {
        type = types.listOf types.str;
        default = [ ];
      };

      config = {
        settings = rec {
          wallpaper = {
            transition = [
              "fade"
              "stripes"
              "wipe"
            ];
            transition_duration = 500;
            directory = wallpapers.outPath;
            automation.enabled = true;
            default.path = "${wallpapers}/01";
          };

          bar.default = {
            start = [
              "launcher"
              "Spacer"
              "workspaces"
            ];
            center = [ "group:center-group" ];
            end = [
              "media"
              "tray"
              "clipboard"
              "notifications"
              "volume"
              "group:network-group"
              "group:power-group"
              "session"
            ];

            background_opacity = 0.97;
            margin_ends = 0;
            position = "bottom";
            radius = 0;
            radius_top_left = 12;
            radius_top_right = 12;
            shadow = false;
            thickness = 48;
            widget_spacing = 8;
            capsule_group = [
              {
                accordion = true;
                accordion_direction = "start";
                enabled = true;
                fill = "surface_container";
                id = "network-group";
                members = [
                  "network"
                  "bluetooth"
                ];
                opacity = 0.0;
                padding = 0.0;
              }
              {
                accordion = true;
                accordion_direction = "start";
                enabled = true;
                fill = "surface_container";
                id = "power-group";
                members = [
                  "battery"
                  "brightness"
                ];
                opacity = 0.0;
                padding = 0.0;
              }
              {
                accordion = true;
                accordion_direction = "end";
                enabled = true;
                fill = "surface_container";
                id = "center-group";
                members = [
                  "clock"
                  "wallpaper"
                ];
                opacity = 0.0;
                padding = 8.0;
              }
            ];
          };

          battery.warning_threshold = 15;
          calendar.enabled = true;

          control_center = {
            show_shortcut_labels = false;
            calendar.show_events_card = true;
          };

          idle.behavior = {
            lock = {
              action = "lock";
              enabled = true;
              timeout = 600.0;
            };

            screen-off = {
              action = "screen_off";
              enabled = true;
              timeout = 660.0;
            };

            lock-and-suspend = {
              action = "lock_and_suspend";
              enabled = true;
              timeout = 900.0;
            };
          };

          idle.behavior_order = map (behavior: behavior.name) (
            sort (a: b: a.value.timeout < b.value.timeout) (attrsToList idle.behavior)
          );

          # Sends a request to noctalia.dev to acquare the WAN-IP
          location.auto_locate = true;

          lockscreen = {
            transition = [ "crt" ];
            transition_duration = 500;
            wallpaper = "${wallpapers}/03.png";
            blurred_desktop = false;

            dnd = true;

            allow_empty_password = true;
            fingerprint = false;
          };

          lockscreen_widgets = {
            enabled = true;
            schema_version = 2;

            widget_order = map (output: "lockscreen-login-box@${output}") config.monitors;
            widget = genAttrs' config.monitors (output: {
              name = "lockscreen-login-box@${output}";
              value = {
                enabled = true;

                cx = 960.0;
                cy = 600.0;
                rotation = 0.0;
                box_width = 400.0;
                box_height = 70.0;

                inherit output;
                placement_height = 1200.0;
                placement_width = 1920.0;

                type = "login_box";
                settings = {
                  background_color = "surface_container";
                  background_opacity = 0.0;
                  background_radius = 0.0;
                  center_password_text = true;
                  input_opacity = 1.0;
                  input_radius = 32.0;
                  layout = "compact";
                  show_caps_lock = false;
                  show_keyboard_layout = false;
                  show_login_button = false;
                  show_media = true;
                  show_session_buttons = false;
                  show_unlock_hint = false;
                  show_weather = true;
                };
              };
            });
          };

          # Grenzen überwinden
          notification.border = false;

          osd = {
            background_opacity = 0.97;
            border = false;
            position = "top_left";
            position_vertical = "top_left";
          };

          plugins.source = [
            {
              kind = "git";
              location = "https://github.com/noctalia-dev/official-plugins";
              name = "official";
            }
            {
              enabled = false;
              kind = "git";
              location = "https://github.com/noctalia-dev/community-plugins";
              name = "community";
            }
          ];

          shell = {
            button_borders = false;
            card_borders = false;
            input_borders = false;
            niri_overview_type_to_launch_enabled = true;
            password_style = "random";
            popup_borders = false;
            popup_shadows = false;
            launcher.categories = false;
            panel = {
              borders = false;
              control_center_position = "center";
              open_near_click_control_center = true;
              open_near_click_session = true;
              session_placement = "floating";
              session_position = "center";
              shadow = false;
              transparency_mode = "glass";
              wallpaper_placement = "floating";
            };
            screenshot.remember_last_region = true;
            shadow.alpha = 0.0;

            greeter_sync.auto_sync = true;
          };

          backdrop.enabled = true;
          theme = {
            mode = "dark";
            # builtin = "Catppuccin";
            # community_palette = "Catppuccin Mocha Pink";
            source = "wallpaper";
            wallpaper_scheme = "m3-tonal-spot";

            templates.community_ids = [ "zed" ];
            templates.builtin_ids = [
              "alacritty"
              "btop"
              "gtk3"
              "gtk4"
              "niri"
              "qt"
            ];
          };

          widget = {
            launcher = {
              custom_image = "${pkgs.papirus-icon-theme}/share/icons/Papirus/64x64@2x/categories/nix-snowflake.svg";
              custom_image_colorize = true;
              scale = 2.0;
            };

            Spacer.length = 16;
            Spacer.type = "spacer";
            workspaces = {
              hide_when_empty = true;
              show_icons = false;
              style = "focus_hint";
            };

            media = {
              album_art_only = true;
              art_size = 32;
              hide_when_no_media = true;
              title_scroll = "on_hover";
            };

            clipboard.enabled = false;
            tray.drawer = true;

            # Hide labels where unnessecary
            brightness.show_label = false;
            network.show_label = false;
            volume.show_label = false;
          };
        };

        constructFiles.settings = mkForce {
          builder = "${getExe' pkgs.remarshal "json2toml"} \"$1\" \"$2\"";
          content = builtins.toJSON config.settings;
          output = mkOverride 0 config.configDrvOutput;
          relPath = mkOverride 0 "noctalia/settings.toml";
        };

        install.modules.nixos =
          { options, config, ... }:

          {
            config = mkMerge [
              (optionalAttrs (options ? sops) {
                sops.secrets.mail.sopsFile = ./secrets.yaml;
                sops.secrets.mail.group = "users";
                sops.secrets.mail.mode = "440";
              })
              (mkIf config.services.displayManager.noctalia-greeter.enable {
                services.displayManager.noctalia-greeter.settings.auth.allow_empty_password = true;
              })
              (mkIf (config.users.users ? hana) {
                services.displayManager.noctalia-greeter.passwordlessSyncUsers = [ "hana" ];
              })
              (mkIf config.services.pcscd.enable {
                services.logind.settings.Login.HandleLidSwitch = "ignore";
                services.logind.settings.Login.HandleLidSwitchExternalPower = "ignore";
              })
              (wrapper.config.install.mkWrapperExtension "noctalia-integrations" (_: {
                config = mkMerge [
                  {
                    monitors = map (monitor: monitor.device.name) (
                      config.hardware.facter.report.hardware.monitor or [ ]
                    );
                  }
                  (optionalAttrs (options ? sops) {
                    settings.calendar.account.contact_hanakretzer_de = {
                      color = "primary";
                      credential_source = "file";
                      name = "Hana";
                      password_file = config.sops.secrets.mail.path;
                      provider = "custom";
                      server_url = "https://dav.theless.one/";
                      type = "caldav";
                      username = "contact@hanakretzer.de";
                    };
                  })
                  (mkIf (config.users.users ? hana) {
                    settings.shell.avatar_path = withSystem config.nixpkgs.hostPlatform.system (
                      { config, ... }: config.legacyPackages.profile-pictures.hana
                    );
                  })
                  (mkIf config.programs.firefox.enable {
                    settings.shell.mpris.blacklist = [ "firefox" ];
                  })
                ];
              }))
            ];
          };
      };
    };
}
