{
  inputs,
  lib,
  flake-parts-lib,
  withSystem,
  config,
  ...
}:

let
  inherit (lib)
    mkOption
    types
    mapAttrs
    attrValues
    ;

  overlayType = lib.mkOptionType {
    name = "nixpkgs-overlay";
    description = "nixpkgs overlay";
    check = lib.isFunction;
    merge = lib.mergeOneOption;
  };
in

{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { system, config, ... }: {
      options.overlays = mkOption {
        type = types.lazyAttrsOf overlayType;
        default = { };
      };

      config._module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = attrValues config.overlays;
      };
    }
  );

  options.overlays = mkOption {
    type = types.lazyAttrsOf overlayType;
    apply = mapAttrs (
      _: overlay: _final: prev:

      withSystem prev.stdenv.hostPlatform.system overlay
    );
    default = { };
  };

  config.flake.overlays = config.overlays;
}
