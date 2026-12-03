{
  lib,
  stdenvNoCC,
  callPackage,
  makeSetupHook,
  zig,
  zls,
}: let
  fetchDeps = callPackage ./fetch-deps.nix {inherit zig;};
  setupHook = makeSetupHook {name = "zig-flake-setup-hook";} ./setup-hook.sh;

  makePackage = {
    stdenv ? stdenvNoCC,
    src,
    depsHash ? null,
    nativeBuildInputs ? [],
    ...
  } @ args:
    stdenv.mkDerivation (final:
      {
        inherit src;
        nativeBuildInputs = nativeBuildInputs ++ [setupHook zig];
      }
      // lib.optionalAttrs (depsHash != null && !(args ? zigDeps)) {
        zigDeps = fetchDeps {
          inherit (final) src;
          name = final.name or null;
          pname = final.pname or null;
          version = final.version or null;
          hash = depsHash;
        };
      }
      // lib.removeAttrs args ["stdenv" "nativeBuildInputs" "depsHash"]);
in
  zig
  // {inherit fetchDeps makePackage;}
  // lib.optionalAttrs (zls != null) {inherit zls;}
