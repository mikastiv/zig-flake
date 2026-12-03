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
    depsHash ? lib.fakeHash,
    nativeBuildInputs ? [],
    ...
  } @ args:
    stdenv.mkDerivation (final:
      {
        inherit src;
        zigDeps = args.zigDeps or fetchDeps {
          inherit (final) src;
          name = final.name or null;
          pname = final.pname or null;
          version = final.version or null;
          hash = depsHash;
        };
        nativeBuildInputs = nativeBuildInputs ++ [setupHook zig];
      }
      // lib.removeAttrs args ["stdenv" "nativeBuildInputs" "depsHash"]);
in
  zig
  // {inherit fetchDeps makePackage;}
  // lib.optionalAttrs (zls != null) {inherit zls;}
