{
  description = "pdfpc - PDF presenter console (fork with per-slide countdown)";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems
        (system: f nixpkgs.legacyPackages.${system});

      # Reuse the nixpkgs build recipe, only swap the source.
      mkPdfpc = pkgs: pkgs.pdfpc.overrideAttrs (old: {
        version = "${old.version}-${self.shortRev or "dirty"}";
        src = self;
        patches = [ ];
      });
    in
    {
      packages = forAllSystems (pkgs: rec {
        pdfpc = mkPdfpc pkgs;
        default = pdfpc;
      });

      overlays.default = final: prev: { pdfpc = mkPdfpc prev; };

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.pdfpc}/bin/pdfpc";
        };
      });
    };
}
