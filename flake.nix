{
  description = "Minimal NixOS + Hjem + Wrappers theming framework";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      lib = import ./lib { inherit (nixpkgs) lib; };

      nixosModules = {
        themix = ./modules/nixos.nix;
        default = self.nixosModules.themix;
      };

      hjemModules = {
        themix = ./modules/hjem.nix;
        default = self.hjemModules.themix;
      };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              nixfmt
              deadnix
              statix
            ];
          };
        }
      );

      checks = forAllSystems (
        system:
        import ./checks {
          inherit self nixpkgs system;
        }
      );
    };
}
