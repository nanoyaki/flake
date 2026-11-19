{ inputs, config, ... }:

{
  flake-file.inputs.luciole.url = "github:noctalia-dev/luciole";

  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.luciole ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.luciole ];
  };

  modules.nixos.luciole =
    { pkgs, ... }:

    {
      imports = [ inputs.luciole.nixosModules.default ];
      nixpkgs.overlays = [ inputs.luciole.overlays.default ];

      programs.luciole.enable = true;
      programs.luciole.package = pkgs.luciole;
    };
}
