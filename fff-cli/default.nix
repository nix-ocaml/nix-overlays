{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  python3,
  zig_0_17,
  llvmPackages,
  libgit2,
  openssl,
  libiconv,
  vimUtils,
  perl,
  writableTmpDirAsHomeHook,
}:

let
  fff-cli-src = fetchFromGitHub {
    owner = "anmonteiro";
    repo = "fff-cli";
    rev = "80080c153fa4504559a8783e98ad21a5f9334ff1";
    hash = "sha256-68zY4d5rimAqDYtC6kmbQ/tPqgGs/PHEqll0GeSUqUQ=";
  };

  fff-nvim-src = fetchFromGitHub {
    owner = "dmtrKovalenko";
    repo = "fff.nvim";
    rev = "3a8d621eaaa938c72724d9b9c280cf9bbb749c0b";
    hash = "sha256-DPC7Ou+GlRE2wndMFRezV/u3Hh5LfbGzaqY0wlJplw4=";
  };

  fffVersion = "0.12.1";

  zigBuildInputs = [
    pkg-config
    zig_0_17
    llvmPackages.libclang
    writableTmpDirAsHomeHook
  ];

  zigEnv = {
    LIBCLANG_PATH = "${llvmPackages.libclang.lib}/lib";
  };

  zigPreBuild = ''
    export HOME="$TMPDIR"
    export ZIG_GLOBAL_CACHE_DIR="$TMPDIR/zig-global-cache"
    export ZIG_LOCAL_CACHE_DIR="$TMPDIR/zig-local-cache"
    mkdir -p "$ZIG_GLOBAL_CACHE_DIR" "$ZIG_LOCAL_CACHE_DIR"
  '';

  # Vendored lock with fff.nvim git sources removed so Cargo uses .nix-fff.
  # Kept in-tree so flake evaluation does not need import-from-derivation.
  fffCliLock = ./Cargo.lock;

  fff-cli-rewritten-src = stdenv.mkDerivation {
    name = "fff-cli-src";
    src = fff-cli-src;
    nativeBuildInputs = [ python3 ];
    dontBuild = true;
    installPhase = ''
      cp -R . "$out"
      chmod -R +w "$out"
      cp -R ${fff-nvim-src} "$out/.nix-fff"
      chmod -R +w "$out/.nix-fff"

      python - "$out/Cargo.toml" <<'PY'
      from pathlib import Path
      import re
      import sys

      cargo_toml = Path(sys.argv[1])

      cargo_toml.write_text(
          re.sub(
              r'^fff = \{ package = "fff-search", git = "https://github.com/dmtrKovalenko/fff\.nvim", (?:branch|rev) = "[^"]+"',
              'fff = { package = "fff-search", path = ".nix-fff/crates/fff-core"',
              re.sub(
                  r'^fff-query-parser = \{ git = "https://github.com/dmtrKovalenko/fff\.nvim", package = "fff-query-parser", (?:branch|rev) = "[^"]+" \}$',
                  'fff-query-parser = { package = "fff-query-parser", path = ".nix-fff/crates/fff-query-parser" }',
                  cargo_toml.read_text(),
                  flags=re.MULTILINE,
              ),
              flags=re.MULTILINE,
          )
      )
      PY
      cp ${fffCliLock} "$out/Cargo.lock"
    '';
  };

  fff-nvim-lib = rustPlatform.buildRustPackage {
    pname = "fff-nvim-lib";
    version = fffVersion;
    src = fff-nvim-src;

    cargoLock = {
      lockFile = ./fff-nvim.Cargo.lock;
    };

    cargoBuildFlags = [
      "-p"
      "fff-nvim"
      "--lib"
    ];

    nativeBuildInputs = zigBuildInputs ++ [ perl ];
    buildInputs = [
      libgit2
      openssl
    ];

    inherit (zigEnv) LIBCLANG_PATH;
    preBuild = zigPreBuild;
    dontUseZigConfigure = true;
    dontUseZigBuild = true;
    dontUseZigCheck = true;
    dontUseZigInstall = true;
    doCheck = false;

    env = {
      OPENSSL_NO_VENDOR = true;
      CI = "1";
      RUSTFLAGS = lib.optionalString stdenv.hostPlatform.isDarwin "-C link-arg=-undefined -C link-arg=dynamic_lookup";
    };

    # cdylib crates do not install the shared library by default.
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/lib"
      find target -name 'libfff_nvim${stdenv.hostPlatform.extensions.sharedLibrary}' -exec cp -v {} "$out/lib/" \;
      runHook postInstall
    '';
  };
in
{
  fff-cli = rustPlatform.buildRustPackage {
    pname = "fff-cli";
    version = "0.1.0";
    src = fff-cli-rewritten-src;

    cargoLock = {
      lockFile = fffCliLock;
    };

    nativeBuildInputs = zigBuildInputs;
    buildInputs = [
      libgit2
      openssl
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [ libiconv ];

    inherit (zigEnv) LIBCLANG_PATH;
    preBuild = zigPreBuild;
    dontUseZigConfigure = true;
    dontUseZigBuild = true;
    dontUseZigCheck = true;
    dontUseZigInstall = true;
    doCheck = false;

    meta = {
      description = "Fast shell-oriented companion to fff.nvim";
      homepage = "https://github.com/anmonteiro/fff-cli";
      license = lib.licenses.mit;
      mainProgram = "fff";
      platforms = lib.platforms.unix;
    };
  };

  fff-mcp = rustPlatform.buildRustPackage {
    pname = "fff-mcp";
    version = fffVersion;
    src = fff-nvim-src;

    cargoLock = {
      lockFile = ./fff-nvim.Cargo.lock;
    };

    cargoBuildFlags = [
      "--package"
      "fff-mcp"
    ];

    nativeBuildInputs = [
      pkg-config
      writableTmpDirAsHomeHook
    ];
    buildInputs = [
      libgit2
      openssl
    ];

    env = {
      OPENSSL_NO_VENDOR = true;
    };

    doCheck = false;

    meta = {
      description = "MCP server for the fff file search engine";
      homepage = "https://github.com/dmtrKovalenko/fff.nvim";
      license = lib.licenses.mit;
      mainProgram = "fff-mcp";
      platforms = lib.platforms.unix;
    };
  };

  fff-nvim = vimUtils.buildVimPlugin {
    pname = "fff.nvim";
    version = fffVersion;
    src = fff-nvim-src;

    postPatch = ''
      substituteInPlace lua/fff/download.lua \
        --replace-fail \
          "return plugin_dir .. '/../target/release'" \
          "return '${fff-nvim-lib}/lib'"
    '';

    nvimSkipModules = [ "empty_config" ];
    doCheck = false;

    passthru = {
      inherit fff-nvim-lib;
    };

    meta = {
      description = "Fast Fuzzy File Finder for Neovim";
      homepage = "https://github.com/dmtrKovalenko/fff.nvim";
      license = lib.licenses.mit;
    };
  };
}
