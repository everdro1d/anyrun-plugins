{ lib
, glib
, makeWrapper
, rustPlatform
, atk
, gtk3
, gtk-layer-shell
, pkg-config
, librsvg
, name
, src ? ./.
, lockFile ? ./Cargo.lock
}:
let
  cargoToml = lib.importTOML ./plugins/${name}/Cargo.toml;
in
rustPlatform.buildRustPackage {
  pname = cargoToml.package.name;
  version = cargoToml.package.version;

  inherit src;

  cargoLock = {
    inherit lockFile;
    outputHashes = {
      "anyrun-interface-25.12.0" = "sha256-zcKI1OUg+Ukst0nasodrhKgBi61XT8vbvdK6/nuuApk=";
      "anyrun-macros-25.12.0" = "sha256-KEEJLERvo04AsPo/SWHFJUmHaGGOVjUoGwA9e8GVIQQ=";
    };
  };

  buildInputs = [
    glib
    atk
    gtk3
    librsvg
    gtk-layer-shell
  ];

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  doCheck = true;
  CARGO_BUILD_INCREMENTAL = "false";
  RUST_BACKTRACE = "full";
  copyLibs = true;
  cargoBuildFlags = [ "-p" name ];
  buildAndTestSubdir = "plugins/${name}";

  meta = {
    description = "The ${name} plugin for Anyrun";
    homepage = "https://github.com/everdro1d/anyrun-plugins";
    license = lib.licenses.mit;
  };
}
