# nixpkg-duckstation

Nix flake packaging the x86_64 Linux AppImage from the [DuckStation preview release](https://github.com/stenzek/duckstation/releases/tag/preview).

```sh
nix build github:dtb11288/nixpkgs-duckstation
nix run github:dtb11288/nixpkgs-duckstation
```

The package is pinned in `nix/package.nix`. The scheduled GitHub Actions workflow checks the `preview` release every six hours, downloads the current `DuckStation-x64.AppImage` with `nix store prefetch-file`, and commits a version/hash update when DuckStation publishes a new build.

The updater follows the same `.nixpkg-sync.json` plus reusable workflow pattern as [`RogerNavelsaker/nixpkg-pi-bolt`](https://github.com/RogerNavelsaker/nixpkg-pi-bolt), but uses DuckStation's rolling `preview` release API rather than a versioned release tag.

This project is intentionally standalone; it does not modify the parent NixOS flake. Consume it from another flake with:

```nix
inputs.duckstation.url = "github:dtb11288/nixpkgs-duckstation";

# In a module receiving `inputs`:
environment.systemPackages = [
  inputs.duckstation.packages.${pkgs.system}.default
];
```
