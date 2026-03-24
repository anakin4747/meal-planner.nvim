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

                plenaryPatched = pkgs.vimPlugins.plenary-nvim.overrideAttrs (old: {
                    patches = (old.patches or []) ++ [
                        ./.plenary-patches/0001-add-custom-error-msg-handling.patch
                        ./.plenary-patches/0002-style-remove-whitespace-and-make-ALLCAPS-msgs.patch
                    ];
                });

                neovimWithPlugins = pkgs.neovim.override {
                    configure = {
                        packages.myPlugins = {
                            start = [ plenaryPatched ];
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
