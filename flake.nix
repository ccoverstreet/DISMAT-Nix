{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    nixpkgs-2605.url = "https://channels.nixos.org/nixos-26.05/nixexprs.tar.zst";
  };

  outputs = inputs: {
    packages = builtins.mapAttrs (
      system: _:
      let
        pkgs = import inputs.nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        apps = {
          Dioptas = pkgs.callPackage ./Dioptas/default.nix { };
          RMCProfile = pkgs.callPackage ./RMCProfile/default.nix { };
          GSAS-II = pkgs.callPackage ./GSAS-II/default.nix { };
          PDFgui = pkgs.callPackage ./PDFgui/default.nix { };
          VESTA = pkgs.callPackage ./VESTA/default.nix { nixpkgs-2605 = inputs.nixpkgs-2605; };
        };
      in
      {
        Dioptas = apps.Dioptas;
        RMCProfile = apps.RMCProfile;
        GSAS-II = apps.GSAS-II;
        PDFgui = apps.PDFgui;
        VESTA = apps.VESTA;

        default = pkgs.symlinkJoin {
          name = "all-apps";
          paths = builtins.attrValues apps;
        };
      }
    ) inputs.nixpkgs.legacyPackages;
  };
}
