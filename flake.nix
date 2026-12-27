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

      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          eval = nixpkgs.lib.evalModules {
            specialArgs = {
              inherit pkgs;
            };
            modules = [
              self.nixosModules.default
              {
                _module.check = false;
              }
            ];
          };
          srcPrefix = "${toString self}/";
          optionsDoc = pkgs.nixosOptionsDoc {
            options = {
              inherit (eval.options) themix;
            };
            transformOptions =
              opt:
              opt
              // {
                declarations = map (
                  decl:
                  let
                    declStr = toString decl;
                  in
                  if nixpkgs.lib.hasPrefix srcPrefix declStr then
                    let
                      rel = nixpkgs.lib.removePrefix srcPrefix declStr;
                    in
                    {
                      name = rel;
                      url = "https://github.com/higgs-porter-bridges/themix/blob/master/${rel}";
                    }
                  else
                    decl
                ) opt.declarations;
              };
          };
        in
        {
          docs = pkgs.runCommand "themix-docs" { nativeBuildInputs = [ pkgs.ndg ]; } ''
            ndg -c ${./ndg.toml} html \
              --input-dir ${./docs} \
              --template-dir ${./templates/ndg} \
              --output-dir "$out" \
              --module-options "${optionsDoc.optionsJSON}/share/doc/nixos/options.json" \
              --revision master
          '';
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              ndg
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
