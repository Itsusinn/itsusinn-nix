{
  description = "itsusinn-nix packages, overlay and NixOS modules";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      # Packages outside x86_64-linux are selected explicitly so Linux/x86_64-only
      # desktop derivations are not evaluated on unsupported platforms.
      portablePackages = {
        aarch64-linux = [
          "codspeed"
          "valgrind-codspeed"
        ];
        aarch64-darwin = [ "codspeed" ];
      };
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      # Nix Helper Functions
      lib = {
        packagesFor = pkgs: import ./pkgs { inherit pkgs; };
      };
      # Nix packages
      packages = forAllSystems (
        system:
        let
          allPkgs = self.lib.packagesFor nixpkgs.legacyPackages.${system};
        in
        if builtins.hasAttr system portablePackages then
          nixpkgs.lib.getAttrs portablePackages.${system} allPkgs
        else
          allPkgs
      );

      overlays = {
        default = final: prev: import ./pkgs { inherit final prev; };
      };
      # Nix modules
      nixosModules = {
        default = import ./nixos { ihsinOverlay = self.overlays.default; };
        fake-windows = ./nixos/fake-windows/module.nix;
        rustdesk-drm = ./nixos/rustdesk-drm/module.nix;
      };
    };
}
