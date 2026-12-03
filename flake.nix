{
  description = "A Nix flake for the Zig programming language";
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  outputs =
    {
      self,
      nixpkgs,
    }:
    {
      releases =
        let
          inherit (nixpkgs) lib;

          stable = import ./releases/stable.nix;

          named = release: {
            name = "zig_" + lib.replaceStrings [ "." ] [ "_" ] release._version;
            value = release;
          };
        in
        builtins.listToAttrs (map named stable)
        // {
          default = lib.last stable;
        };

      packages =
        builtins.mapAttrs
          (
            system: pkgs:
            let
              inherit (pkgs) lib;
              versionSuffix = version: lib.replaceStrings [ "." ] [ "_" ] (lib.versions.majorMinor version);
              availablePackage =
                name:
                let
                  candidate = builtins.tryEval (pkgs.${name} or null);
                in
                if
                  candidate.success
                  && candidate.value != null
                  && lib.meta.availableOn pkgs.stdenv.hostPlatform candidate.value
                then
                  candidate.value
                else
                  null;
              compilerFor = release: availablePackage ("zig_" + versionSuffix release._version);
              supported = lib.filterAttrs (_: release: compilerFor release != null) (
                removeAttrs self.releases [ "default" ]
              );
              package =
                release:
                pkgs.callPackage ./package rec {
                  zig = compilerFor release;
                  zls = availablePackage ("zls_" + versionSuffix zig.version);
                };
              latest = lib.last (
                lib.sort (a: b: lib.versionOlder a._version b._version) (builtins.attrValues supported)
              );
            in
            builtins.mapAttrs (_: package) supported
            // lib.optionalAttrs (supported != { }) { default = package latest; }
          )
          (
            nixpkgs.lib.filterAttrs (
              _: pkgs: (builtins.tryEval pkgs.stdenv.hostPlatform.system).success
            ) nixpkgs.legacyPackages
          );

      devShells = builtins.mapAttrs (
        system:
        builtins.mapAttrs (
          name: zig:
          let
            pkgs = nixpkgs.legacyPackages.${system};
          in
          pkgs.mkShellNoCC {
            packages = [
              pkgs.bash
              zig
            ]
            ++ pkgs.lib.optional (zig ? zls) zig.zls;
          }
        )
      ) self.packages;

      templates = {
        default = {
          path = ./templates/default;
          description = "Simple Nix flake for a package using the latest stable Zig release";
        };
      };
    };
}
