{
  description = "My Neovim config, immortalized in Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.callPackage ./nix/package.nix { inherit nixpkgs; };
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          meta.description = "Neovim with my config";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/nvim";
        };
      });

      # Exposes the package built from this flake's own pinned nixpkgs, so the
      # editor doesn't drift with whatever nixpkgs the consumer uses.
      overlays.default = final: _prev: {
        nvim-flake = self.packages.${final.stdenv.hostPlatform.system}.default;
      };

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
