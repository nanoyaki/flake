{ inputs, lib, ... }:

let
  inherit (lib) mkAliasOptionModule;
in

{
  imports = [
    inputs.wrappers.flakeModules.wrappers
    (mkAliasOptionModule
      [
        "modules"
        "wrappers"
      ]
      [
        "flake"
        "wrappers"
      ]
    )
  ];

  flake-file.inputs.wrappers.url = "github:nix-community/nix-wrapper-modules";
}
