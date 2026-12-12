{
  description = "Anyrun plugin development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      eachSystem = f:
        nixpkgs.lib.foldl' nixpkgs.lib.recursiveUpdate { } (
          map (system: nixpkgs.lib.mapAttrs (_: value: { ${system} = value; }) (f system)) systems
        );
    in eachSystem (system: let
        pkgs = import nixpkgs { inherit system; };

        mkPlugin = name: pkgs.callPackage ./plugins.nix {
          inherit name;
          src = pkgs.lib.fileset.toSource {
            root = ./.;
            fileset = pkgs.lib.fileset.unions [
              ./Cargo.toml
              ./Cargo.lock
              ./plugins
            ];
          };
          lockFile = ./Cargo.lock;
        };

        bookmarks-launcher = mkPlugin "bookmarks-launcher";
        tmuxinator-launcher = mkPlugin "tmuxinator-launcher";
      in
      {
        formatter = pkgs.nixfmt-rfc-style;

        packages = {
          inherit bookmarks-launcher tmuxinator-launcher;
          default = bookmarks-launcher;
        };

        devShells.default = pkgs.mkShell {
          name = "anyrun-plugin-dev";
          inputsFrom = [
            bookmarks-launcher
            tmuxinator-launcher
          ];

          packages = with pkgs; [
            rust-analyzer
            clippy
            rustfmt
          ];

          RUST_BACKTRACE = "1";
          RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";

          shellHook = ''
            echo "Anyrun plugin development environment"
            echo "Rust version:  $(rustc --version)"
            echo ""
            echo "Available commands:"
            echo "  cargo build --release  - Build plugins"
            echo "  cargo check            - Check for errors"
            echo "  cargo clippy           - Run linter"
            echo ""
          '';
        };

        checks = {
          inherit bookmarks-launcher tmuxinator-launcher;
        };
      }
    );
}
