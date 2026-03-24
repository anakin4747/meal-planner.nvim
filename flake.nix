{
    description = "meal-planner.nvim - a Neovim meal planning plugin";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
        flake-utils.url = "github:numtide/flake-utils";
    };

    outputs = { self, nixpkgs, flake-utils }:
        flake-utils.lib.eachDefaultSystem (system:
            let
                pkgs = nixpkgs.legacyPackages.${system};

                neovimWithPlugins = pkgs.neovim.override {
                    configure = {
                        packages.myPlugins = {
                            start = [ pkgs.vimPlugins.plenary-nvim ];
                        };
                    };
                };
            in
            {
                devShells.default = pkgs.mkShell {
                    packages = [ neovimWithPlugins ];
                };
            }
        );
}
