# zig-flake

This Nix flake uses stable Zig compilers from nixpkgs and provides a dependency
fetcher and a `makePackage` helper for Zig projects.

## Usage

Versioned flake outputs select the nixpkgs compiler for the same major and minor
version. For example, `zig_0_16_0` uses `pkgs.zig_0_16`, and
`zig_0_17_1` uses `pkgs.zig_0_17`. Nixpkgs determines the patch version and
supported platforms. The flake exposes only versions available in its nixpkgs input.

Here's a simple example of a packaging a Zig project using a flake.nix:

```nix
{
  inputs.zig.url = "github:mikastiv/zig-flake";
  outputs = {zig, ...}: {
    packages =
      builtins.mapAttrs (system: zigPkgs: {
        default = zigPkgs.default.makePackage {
          pname = "<package name>";
          version = "0.1.0";
          src = ./.;
          zigReleaseMode = "fast"; # or "safe" or "small"; only needed if you don't set a preferred release mode in your build.zig
          # depsHash = "sha256-..."; # Required for external Zig dependencies.
        };
      })
      zig.packages;
  };
}
```

Set `depsHash` only if the project needs Nix to fetch external Zig dependencies.

The flake also provides a development shell with the latest stable Zig release and
a matching ZLS package from nixpkgs when available. For example, the Zig 0.16
shell uses `pkgs.zls_0_16`.

```sh
nix develop github:mikastiv/zig-flake
```
