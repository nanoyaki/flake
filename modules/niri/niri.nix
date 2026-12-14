{ lib, config, ... }@flake:

let
  inherit (lib)
    optionals
    optionalAttrs
    mkIf
    mkMerge
    mkOption
    types
    getExe
    getExe'
    mkDefault
    makeSearchPath
    mkForce
    ;

  mkWindowRules =
    {
      app-id,
      open-on-workspace,
      blur ? false,
    }:
    [
      (
        {
          matches = [ { inherit app-id; } ];
          inherit open-on-workspace;
        }
        // optionalAttrs blur {
          background-effect = {
            blur = true;
            xray = false;
          };
        }
      )
    ]
    ++ optionals blur [
      {
        matches = [
          {
            inherit app-id;
            is-focused = true;
          }
        ];
        opacity = 0.97;
      }
      {
        matches = [
          {
            inherit app-id;
            is-focused = false;
          }
        ];
        opacity = 0.8;
      }
    ];

  mkMode = attrs: "${toString attrs.width}x${toString attrs.height}@${toString attrs.refresh}";
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.niri ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.niri ];

    programs.niri.extraSettings = [
      {
        workspace = _: {
          props = [ "term" ];
          content.open-on-output = [ "DP-1" ];
        };
      }
      {
        workspace = _: {
          props = [ "browser" ];
          content.open-on-output = [ "HDMI-A-1" ];
        };
      }
      {
        workspace = _: {
          props = [ "chat" ];
          content.open-on-output = [ "HDMI-A-1" ];
        };
      }
      {
        workspace = _: {
          props = [ "mail" ];
          content.open-on-output = [ "HDMI-A-1" ];
        };
      }
    ];

    programs.niri.settings = {
      outputs."DP-1" = {
        mode = mkMode {
          width = 1920;
          height = 1080;
          refresh = 144.001;
        };

        scale = 1.0;
        position = _: {
          props.x = 0;
          props.y = 0;
        };
        variable-refresh-rate = _: { };
        focus-at-startup = _: { };
      };

      outputs."HDMI-A-1" = {
        mode = mkMode {
          width = 1920;
          height = 1080;
          refresh = 60.000;
        };

        scale = 1.0;
        position = _: {
          props.x = 1920;
          props.y = 0;
        };
      };
    };
  };

  modules.nixos.niri =
    { pkgs, config, ... }:

    let
      niri-session = getExe' config.programs.niri.package "niri-session";
      tuigreet-config = (pkgs.formats.toml { }).generate "tuigreet.toml" {
        display.show_time = true;
        display.greeting = "Good meow meow!";

        remember.username = true;
        remember.user_session = true;

        secret.characters = "●";

        user_menu.enabled = true;
        session.sessions_dirs = makeSearchPath "share/wayland-sessions" [ config.programs.niri.package ];

        theme = {
          border = "#A08C8A";
          text = "#F1DEDC";
          time = "#E1C28C";
          container = "#1A1110";
          title = "#FFB3AD";
          greet = "#E7BDB9";
          prompt = "#FFB3AD";
          input = "#F1DEDC";
          action = "#E1C28C";
          button = "#FFB3AD";
        };
      };
    in

    {
      imports = [ flake.config.modules.wrappers.niri.install ];

      services.upower.enable = true;
      programs.niri.enable = true;
      programs.niri.package = config.wrappers.niri.wrapper;

      programs.nautilus-open-any-terminal = mkIf (config.programs.alacritty.enable or false) {
        enable = true;
        terminal = "alacritty";
      };

      programs.xwayland.enable = true;

      services.displayManager.defaultSession = "niri";
      services.greetd = {
        enable = true;
        useTextGreeter = true;

        settings = {
          initial_session.command = niri-session;
          initial_session.user = "hana";

          default_session.command = "${getExe pkgs.tuigreet} --config '${tuigreet-config}' --cmd '${niri-session}'";
          default_session.user = "greeter";
        };
      };

      services.gnome.gcr-ssh-agent.enable = mkForce false;
    };

  modules.wrappers.niri =
    { wlib, pkgs, ... }@wrapper:

    {
      imports = [ wlib.wrapperModules.niri ];

      runtimePkgs = with pkgs; [
        wireplumber
        xwayland-satellite
        brightnessctl
        nautilus
      ];

      install.modules.nixos =
        { pkgs, config, ... }:

        let
          msg =
            action:
            [
              "noctalia"
              "msg"
            ]
            ++ action;
        in

        {
          options.programs.niri.extraSettings = mkOption {
            type = types.listOf (types.attrsOf wlib.types.attrsRecursive);
            default = wrapper.config.extraSettings;
          };

          options.programs.niri.settings = mkOption {
            type = types.submodule { freeformType = wlib.types.attrsRecursive; };
            default = { };
          };

          config = wrapper.config.install.mkWrapperExtension "niri-integrations" (_: {
            config = mkMerge [
              { inherit (config.programs.niri) settings extraSettings; }
              (mkIf (config.programs.wayle.enable or false) {
                settings = {
                  debug.honor-xdg-activation-with-invalid-serial = { };

                  window-rules = [
                    {
                      geometry-corner-radius = 24;
                      clip-to-geometry = true;
                    }
                    {
                      matches = [ { app-id = "com.wayle.settings"; } ];
                      open-floating = true;
                      default-column-width.fixed = 1080;
                      default-window-height.fixed = 920;
                    }
                  ];

                  spawn-at-startup = [ "wayle" ];

                  layer-rules = [
                    # Blurry copy of the wallpaper in the overview
                    {
                      matches = [ { namespace = "^awww-daemon$"; } ];
                      place-within-backdrop = true;
                    }
                    # More blur
                    {
                      matches = [
                        { namespace = ''^wayle-(bar-[^\"]+|notification-popup)$''; }
                      ];
                      background-effect.xray = false;
                    }
                  ];

                  binds = {
                    "Mod+Minus".spawn = [ "wayle-settings" ];

                    XF86AudioMicMute.spawn = [
                      "wayle"
                      "audio"
                      "input-mute"
                    ];
                    XF86AudioMute.spawn = [
                      "wayle"
                      "audio"
                      "output-mute"
                    ];

                    XF86AudioRaiseVolume.spawn = [
                      "wayle"
                      "audio"
                      "output-volume"
                      "+5"
                    ];
                    XF86AudioLowerVolume.spawn = [
                      "wayle"
                      "audio"
                      "output-volume"
                      "-5"
                    ];
                  };
                };
              })
              (mkIf (config.programs.rofi.enable or false) {
                settings.layer-rules = [
                  {
                    matches = [ { namespace = "rofi"; } ];
                    background-effect.blur = true;
                    background-effect.xray = false;
                  }
                ];

                settings.binds."Mod+Space".spawn = "launcher";
              })
              (mkIf config.services.oo7.enable {
                settings.spawn-at-startup = [ "oo7-daemon" ];
              })
              (mkIf (config.programs.noctalia.enable && config.services.oo7.enable) (
                let
                  lock =
                    action:

                    getExe (pkgs.writeShellScriptBin "lock" "oo7-cli lock && noctalia msg session ${action}");
                in

                {
                  settings.binds."Mod+L".spawn = lock "lock";
                  settings.switch-events.lid-close.spawn = lock "lock-and-suspend";
                }
              ))
              (mkIf ((!config.programs.noctalia.enable) && config.services.oo7.enable) {
                settings.binds."Mod+L".spawn = [
                  "oo7-cli"
                  "lock"
                ];

                settings.switch-events.lid-close.spawn = [
                  "oo7-cli"
                  "lock"
                ];
              })
              (mkIf (config.programs.noctalia.enable && (!config.services.oo7.enable)) {
                settings.binds."Mod+L".spawn = msg [
                  "session"
                  "lock"
                ];

                settings.switch-events.lid-close.spawn = msg [
                  "session"
                  "lock-and-suspend"
                ];
              })
              (mkIf (!config.programs.noctalia.enable && !(config.programs.wayle.enable or false)) {
                settings.binds = {
                  XF86AudioRaiseVolume.allow-when-locked = true;
                  XF86AudioRaiseVolume.spawn = [
                    "wpctl"
                    "set-volume"
                    "@DEFAULT_AUDIO_SINK@"
                    "0.05+"
                  ];

                  XF86AudioLowerVolume.allow-when-locked = true;
                  XF86AudioLowerVolume.spawn = [
                    "wpctl"
                    "set-volume"
                    "@DEFAULT_AUDIO_SINK@"
                    "0.05-"
                  ];

                  XF86AudioMute.allow-when-locked = true;
                  XF86AudioMute.spawn = [
                    "wpctl"
                    "set-mute"
                    "@DEFAULT_AUDIO_SINK@"
                    "toggle"
                  ];

                  XF86AudioMicMute.allow-when-locked = true;
                  XF86AudioMicMute.spawn = [
                    "wpctl"
                    "set-mute"
                    "@DEFAULT_AUDIO_SOURCE@"
                    "toggle"
                  ];

                  # Brightness
                  XF86MonBrightnessUp.allow-when-locked = true;
                  XF86MonBrightnessUp.spawn = [
                    "brightnessctl"
                    "s"
                    "+5%"
                  ];

                  XF86MonBrightnessDown.allow-when-locked = true;
                  XF86MonBrightnessDown.spawn = [
                    "brightnessctl"
                    "s"
                    "5%-"
                  ];
                };
              })
              # option might not exist
              (mkIf (config.programs.alacritty.enable or false) {
                settings = {
                  spawn-at-startup = [ "alacritty" ];
                  binds."Mod+T".spawn = "alacritty";
                  window-rules = mkWindowRules {
                    app-id = "^Alacritty$";
                    open-on-workspace = "term";
                    blur = true;
                  };
                };
              })
              (mkIf (config.programs.helium.enable or false) {
                settings.spawn-at-startup = [ "helium" ];
                settings.window-rules = mkWindowRules {
                  app-id = "^helium$";
                  open-on-workspace = "browser";
                };
              })
              (mkIf config.programs.thunderbird.enable {
                settings.spawn-at-startup = [ "thunderbird" ];
                settings.window-rules = mkWindowRules {
                  app-id = "^thunderbird$";
                  open-on-workspace = "mail";
                };
              })
              (mkIf (config.programs.gram.enable or false) {
                settings.window-rules = mkWindowRules {
                  app-id = "app.liten.Gram";
                  open-on-workspace = "term";
                  blur = true;
                };
              })
              (mkIf (config.i18n.inputMethod.type == "fcitx5") {
                settings.spawn-at-startup = [
                  [
                    "fcitx5"
                    "-d"
                    "--replace"
                  ]
                ];
              })
              (mkIf (config.programs.equibop.enable or false) {
                settings.spawn-at-startup = [ "equibop" ];
                settings.window-rules = mkWindowRules {
                  app-id = "^equibop$";
                  open-on-workspace = "chat";
                };
              })
              (mkIf (config.programs.signal.enable or false) {
                settings.spawn-at-startup = [ "signal-desktop" ];
                settings.window-rules = mkWindowRules {
                  app-id = "^signal$";
                  open-on-workspace = "chat";
                };
              })
              (mkIf (config.programs.sable.enable or false) {
                settings.spawn-at-startup = [ "sable" ];
                settings.window-rules = mkWindowRules {
                  app-id = "^moe.sable.client$";
                  open-on-workspace = "chat";
                };
              })
            ];
          });
        };

      extraSettings = mkDefault [
        { workspace = _: { props = [ "browser" ]; }; }
        { workspace = _: { props = [ "term" ]; }; }
        { workspace = _: { props = [ "chat" ]; }; }
        { workspace = _: { props = [ "mail" ]; }; }
      ];

      settings = {
        blur = {
          passes = 2;
          offset = 3.0;
          noise = 0.03;
          saturation = 1.0;
        };

        layer-rules = [
          {
            matches = [ { namespace = "^wallpaper$"; } ];
            place-within-backdrop = true;
          }
          {
            matches = [ { namespace = "^launcher$"; } ];
            opacity = 0.8;
            background-effect = {
              blur = true;
              xray = false;
            };
          }
        ];

        prefer-no-csd = true;

        layout = {
          focus-ring.off = _: { };
          background-color = "transparent";

          border = {
            off = _: { };
            width = 0;
            active-gradient = _: {
              props = {
                angle = 0;
                from = "oklch(0.8025 0.1203 226.51 / 20%)";
                to = "oklch(0.8118 0.0912 6.32 / 20%)";
                "in" = "oklch shorter hue";
              };
            };
            inactive-gradient = _: {
              props = {
                angle = 0;
                from = "oklch(0.8025 0.1203 226.51 / 20%)";
                to = "oklch(0.8118 0.0912 6.32 / 20%)";
                "in" = "oklch shorter hue";
              };
            };
          };

          preset-column-widths = [
            { proportion = 0.25; }
            { proportion = 0.5; }
            { proportion = 0.75; }
            { proportion = 1.0; }
          ];

          preset-window-heights = [
            { proportion = 0.33333; }
            { proportion = 0.5; }
            { proportion = 0.66667; }
            { proportion = 1.0; }
          ];

          default-column-width.proportion = 0.5;

          gaps = 6;
          struts = {
            left = 0;
            right = 0;
            top = 0;
            bottom = 0;
          };

          tab-indicator = {
            hide-when-single-tab = true;
            place-within-column = true;
            position = "left";
            corner-radius = 24.0;
            gap = -12.0;
            gaps-between-tabs = 10.0;
            width = 4.0;
            length = _: { props.total-proportion = 0.1; };
          };
        };
        overview.zoom = 0.3;
        binds = {
          "Mod+Shift+X".quit = _: { props.skip-confirmation = false; };
          "Mod+Shift+Q".close-window = _: { };
          F11.show-hotkey-overlay = _: { };
          "Mod+F11".maximize-column = _: { };
          "Mod+Shift+F11".fullscreen-window = _: { };
          "Mod+W".switch-preset-column-width = _: { };
          "Mod+Shift+W".switch-preset-window-height = _: { };
          "Mod+Shift+Space".toggle-window-floating = _: { };
          "Mod+Tab".toggle-overview = _: { };

          "Mod+1".focus-workspace = "browser";
          "Mod+2".focus-workspace = "chat";
          "Mod+3".focus-workspace = "term";
          "Mod+4".focus-workspace = "mail";

          "Mod+Left".focus-column-or-monitor-left = _: { };
          "Mod+Right".focus-column-or-monitor-right = _: { };
          "Mod+Up".focus-window-or-workspace-up = _: { };
          "Mod+Down".focus-window-or-workspace-down = _: { };

          "Mod+Shift+Left".move-column-left-or-to-monitor-left = _: { };
          "Mod+Shift+Right".move-column-right-or-to-monitor-right = _: { };
          "Mod+Shift+Up".move-column-to-workspace-up = _: { };
          "Mod+Shift+Down".move-column-to-workspace-down = _: { };

          "Mod+Control+Left".swap-window-left = _: { };
          "Mod+Control+Right".swap-window-right = _: { };
          "Mod+Control+Up".move-window-up-or-to-workspace-up = _: { };
          "Mod+Control+Down".move-window-down-or-to-workspace-down = _: { };

          "Mod+Comma".consume-or-expel-window-left = _: { };
          "Mod+Period".consume-or-expel-window-right = _: { };

          Print.screenshot-screen = _: { };
          "Mod+Shift+S".screenshot = _: { };
        };

        spawn-at-startup = [ "xwayland-satellite" ];

        input = {
          touchpad.tap = _: { };
          touchpad.natural-scroll = _: { };
          mouse.accel-profile = "flat";
          focus-follows-mouse = _: { props.max-scroll-amount = "20%"; };
          warp-mouse-to-focus = _: { props.mode = "center-xy"; };
          keyboard.xkb.layout = "de";
        };

        cursor = {
          xcursor-theme = "Wii-Pointer-P1";
          xcursor-size = 36;
        };

        environment = {
          CLUTTER_BACKEND = "wayland";
          MOZ_ENABLE_WAYLAND = "1";
          NIXOS_OZONE_WL = "1";
          QT_QPA_PLATFORM = "wayland";
          QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
          SDL_VIDEODRIVER = "wayland";
        };
      };
    };
}
