# This might be helfpul later:
# https://www.reddit.com/r/NixOS/comments/6hswg4/how_do_i_turn_an_overlay_into_a_proper_package_set/
self: super:

let
  inherit (super)
    lib
    stdenv
    fetchFromGitHub
    fetchurl
    callPackage
    haskell
    haskellPackages
    ;

  overlayOCamlPackages = attrs: import ../ocaml/overlay-ocaml-packages.nix attrs;
in

(overlayOCamlPackages {
  inherit self super;
  overlays = [
    (callPackage ../ocaml {
      super-opam = super.opam;
      super-opaline = super.opaline;
      oniguruma-lib = super.oniguruma;
      ocsigen-i18n = self.ocsigen-i18n;
    })
  ];
})
// {
  # Place a canary
  __nix-ocaml-overlays-applied = 1;

  # Override `pkgs.nix` to the unstable channel
  nix = super.nixVersions.latest;

  # Other packages

  abella = self.ocamlPackages.buildDunePackage {
    pname = "abella";
    version = "2.1.0.2";
    minimalOCamlVersion = "5.3";
    src = fetchurl {
      url = "https://github.com/abella-prover/abella/archive/refs/tags/v2.1.0.2.tar.gz";
      hash = "sha256-DfTmIslz8I+Xp6G8viOQ8MgQh8e9uoj1eO3lLu4Fs64=";
    };
    nativeBuildInputs = [ self.ocamlPackages.menhir ];
    buildInputs = with self.ocamlPackages; [
      base64
      cmdliner
      ppxlib
      re
      yojson
    ];
    doCheck = true;
    checkInputs = [ self.ocamlPackages.alcotest ];
    postInstall = ''
      mkdir -p $out/share/emacs/site-lisp/abella
      cp emacs/*.el $out/share/emacs/site-lisp/abella/
    '';
    inherit (super.abella) meta;
  };

  ocsigen-i18n = super.ocsigen-i18n.overrideAttrs (_: {
    version = "6.0.0";
    minimalOCamlVersion = "4.14";
    src = fetchurl {
      url = "https://github.com/ocsigen/ocsigen-i18n/archive/refs/tags/6.0.0.tar.gz";
      hash = "sha256-ZpSfp42ISiT1ybkSKFFATpNSwZVRDKMZxH7hGp4bt6g=";
    };
  });

  merge-fmt = super.merge-fmt.overrideAttrs (_: {
    version = "0.5.1";
    src = fetchurl {
      url = "https://github.com/hhugo/merge-fmt/releases/download/0.5.1/merge-fmt-0.5.1.tbz";
      hash = "sha256-dIo9r7zwV7+2LsIznwusKQOF9niNGdcnE1mrNHEi3ZQ=";
    };
    minimalOCamlVersion = "4.14";
    patches = [ ];
  });

  colibri2 = super.colibri2.overrideAttrs (old: {
    version = "0.7.1";
    minimalOCamlVersion = "4.14.1";
    src = fetchurl {
      name = "colibri2-0.7.1.tbz";
      url = "https://git.frama-c.com/pub/colibrics/-/package_files/108/download";
      hash = "sha256-Wy7FzlrxagwdA/Nr1AWXYyWnkfEf6mi2d5qleypzNyw=";
    };
    propagatedBuildInputs =
      map (
        dep:
        if (dep.pname or "") == "colibrilib" then
          dep.overrideAttrs (oldLib: {
            propagatedBuildInputs = oldLib.propagatedBuildInputs ++ [ self.ocaml-ng.ocamlPackages_4_14.flint ];
          })
        else
          dep
      ) old.propagatedBuildInputs
      ++ [ self.ocaml-ng.ocamlPackages_4_14.base ];
  });

  # Frama-C still needs Why3 1.8, while why3find requires 1.9.
  why3find =
    let
      why3 = super.why3.override {
        version = "1.9.0";
        inherit (self.ocamlPackages) dune;
      };
    in
    (super.why3find.override { inherit why3; }).overrideAttrs (_: {
      version = "1.4.0";
      src = fetchurl {
        url = "https://git.frama-c.com/pub/why3find/-/archive/1.4.0/why3find-1.4.0.tar.gz";
        hash = "sha256-zSo4ps/lcFXacU8hW2cyIm4rFGYUkz+D9Nut2l+bEXw=";
      };
      minimalOCamlVersion = "5.2";
      # Dune 3.25 follows (package ...) into Why3's split outputs.
      # Only the local installation and test binaries are needed here.
      postPatch = ''
        substituteInPlace tests/dune --replace-fail '(package why3find)' '../why3find.install'
      '';
      # The tests now ship their own fake prover.
      nativeCheckInputs = [
        why3
        self.ocamlPackages.ocp-indent
        self.headache
      ];
    });

  frama-c = lib.makeOverridable (
    {
      ocamlPackages ? self.ocamlPackages,
      ...
    }@args:
    let
      frama-c = super.frama-c.override ({ inherit (ocamlPackages) dune; } // args);
    in
    if lib.versionOlder ocamlPackages.ocaml.version "5.2" then
      frama-c
    else
      frama-c.overrideAttrs (old: {
        version = "34.0";
        slang = "Selenium";
        src = fetchurl {
          url = "https://www.frama-c.com/download/frama-c-34.0-Selenium.tar.gz";
          hash = "sha256-FzrxDn9C86YUtgbIocI5zEe3ac4VBBsl9gaiuHacBhc=";
        };
        buildInputs = old.buildInputs ++ [ ocamlPackages.fpath ];
        preConfigure = ''
          substituteInPlace Makefile --replace-fail "include ivette/Makefile.installation" ""
        '';
      })
  ) { };

  docfd = super.docfd.overrideAttrs (old: {
    version = "13.2.0";
    src = fetchurl {
      url = "https://github.com/darrenldl/docfd/releases/download/13.2.0/13.2.0.tar.gz";
      hash = "sha256-hpx8JhRptncCoRRvN1W0tVI7uQ+rRl3FEu7dmvuL18Q=";
    };
    sourceRoot = ".";
    minimalOCamlVersion = "5.2";
    patches = [ ];
    buildInputs =
      old.buildInputs
      ++ (with self.ocamlPackages; [
        angstrom
        containers
        fmt
        uucp
      ]);
  });

  anders = super.anders.overrideAttrs (_: {
    version = "5.12.1";
    src = fetchurl {
      url = "https://github.com/groupoid/anders/archive/refs/tags/5.12.1.tar.gz";
      hash = "sha256-1+1CpJhiR/NWJxvKWRK341WY/UypFOFHX3/GyC2i50o=";
    };
  });

  liquidsoap =
    let
      # Liquidsoap 2.4 still requires mm < 0.8.7 and re < 1.14.
      ocamlPackages = self.ocaml-ng.ocamlPackages_4_14.overrideScope (
        final: _: {
          mm = final.callPackage "${super.path}/pkgs/development/ocaml-modules/mm" { };
          re = final.callPackage "${super.path}/pkgs/development/ocaml-modules/re" { };
        }
      );
    in
    (super.liquidsoap.override {
      ocaml-ng = self.ocaml-ng // {
        ocamlPackages_4_14 = ocamlPackages;
      };
    }).overrideAttrs
      (old: {
        version = "2.4.7";
        src = fetchurl {
          url = "https://github.com/savonet/liquidsoap-release-assets/releases/download/v2.4.7/liquidsoap-2.4.7.tar.gz";
          hash = "sha256-iGpf3HlrVhR6DuWAYRV30pX+axgndLG5lNgkXMwcSw4=";
        };
        patches = (old.patches or [ ]) ++ [
          (fetchurl {
            url = "https://github.com/savonet/liquidsoap/commit/2811ecc5848e02419c7d5c56fe7eb6d89af5b955.patch";
            hash = "sha256-JPMqHdjs/6WD7ecg5kGNr+WKEy+1JAUclkFFoGMk1P4=";
          })
        ];
      });

  solo5 = super.solo5.overrideAttrs (old: {
    # Solo5 only builds the virtio image tooling on x86-64.
    installPhase =
      if stdenv.hostPlatform.isx86_64 then
        old.installPhase
      else
        ''
          runHook preInstall
          export DESTDIR=$out
          export PREFIX=$out
          make install
          runHook postInstall
        '';
  });

  libpq =
    if stdenv.hostPlatform.isMusl then
      # Use the client-only recipe. The full PostgreSQL build below adds
      # ICU for collations, libxml2 for SQL/XML and libuuid for uuid-ossp.
      # NUMA (--with-libnuma) and async I/O (--with-liburing) are server
      # features. Readline provides history and line editing in psql.
      (super.libpq.override {
        openssl = self.openssl-oc;
        # PostgreSQL 18 requires zoneinfo or zic when cross-compiling,
        # even for libpq. Reuse the build platform's zoneinfo.
        tzdata = super.buildPackages.tzdata;
        # curlSupport enables --with-libcurl for OAuth 2.0 client flows.
        # curl brings in krb5 (GSSAPI), nghttp2 (HTTP/2) and ngtcp2/nghttp3 (HTTP/3).
        curlSupport = false;
        gssSupport = false; # --with-gssapi for Kerberos authentication
      }).overrideAttrs
        (old: {
          # Use the same PostgreSQL release as the native overlay.
          inherit (super.postgresql_18) version src;
          # Archive compression (zlib, LZ4 and Zstd) belongs to pg_dump
          # and pg_restore. Static libpq links against libssl and libcrypto.
          buildInputs = lib.remove self.zlib old.buildInputs;
          propagatedBuildInputs = [ self.openssl-oc.dev ];
          configureFlags = old.configureFlags ++ [ "--without-zlib" ];
        })
    else
      (super.callPackage "${super.path}/pkgs/servers/sql/postgresql/generic.nix" (
        import "${super.path}/pkgs/servers/sql/postgresql/18.nix"
        // {
          inherit self;
          # Nixpkgs switches to LLVM and lld, which breaks cross-compilation.
          overrideCC = _: _: stdenv;
          openssl = self.openssl-oc;
          lz4 = self.lz4-oc;
          zstd = self.zstd-oc;
          zlib = self.zlib-oc;

          # We replace configureFlags below. To enable a feature, restore
          # its build inputs and add the corresponding PostgreSQL flag.
          systemdSupport = false; # --with-systemd for service notifications
          gssSupport = false; # --with-gssapi for Kerberos authentication
          jitSupport = false; # --with-llvm for query JIT compilation
          pamSupport = false; # --with-pam for PAM authentication
          perlSupport = false; # --with-perl for PL/Perl
          pythonSupport = false; # --with-python for PL/Python
          tclSupport = false; # --with-tcl for PL/Tcl
        }
      )).overrideAttrs
        (
          finalAttrs: o:
          let
            pg_config = super.writeShellScriptBin "pg_config" (
              builtins.readFile "${super.path}/pkgs/servers/sql/postgresql/pg_config.sh"
            );
          in
          {
            env = {
              CFLAGS =
                "-fdata-sections -ffunction-sections"
                + (if stdenv.cc.isClang then " -flto" else " -fmerge-constants -Wl,--gc-sections");
              NIX_CFLAGS_COMPILE = "-UUSE_PRIVATE_ENCODING_FUNCS";
            };
            doCheck = false;
            doInstallCheck = false;

            postPatch =
              o.postPatch
              + lib.optionalString (o.dontDisableStatic or false) ''
                substituteInPlace src/interfaces/libpq/Makefile \
                --replace-fail "echo 'libpq must not be calling any function which invokes exit'; exit 1;" "echo;"
              '';

            configureFlags = [
              "--without-ldap" # ldapSupport and --with-ldap for LDAP auth and connection lookup
              "--without-readline" # remove for psql history and line editing
              "--with-openssl"
              "--with-libxml"
              "--sysconfdir=/etc"
              "--with-system-tzdata=${self.tzdata}/share/zoneinfo"
              "--enable-debug"
              "--with-icu"
              "--with-lz4"
              "--with-zstd"
              "--with-uuid=e2fs"
            ]
            ++ lib.optionals stdenv.hostPlatform.isRiscV [ "--disable-spinlocks" ]
            # This could be removed once the upstream issue is resolved:
            # https://postgr.es/m/flat/427c7c25-e8e1-4fc5-a1fb-01ceff185e5b%40technowledgy.de
            ++ lib.optionals stdenv.hostPlatform.isDarwin [ "LDFLAGS_EX_BE=-Wl,-export_dynamic" ];

            propagatedBuildInputs = with self; [
              lz4-oc
              zstd-oc
              zlib-oc
              libuuid
              libxml2
              icu
              openssl-oc.dev
            ];
            # Use a single output derivation. The upstream PostgreSQL derivation
            # produces multiple outputs (including "out" and "lib"), and then puts some
            # lib/ artifacts in `$lib/lib` and some in `$out/lib`. This causes the
            # pkg-config `--libs` flags to be invalid (since it only knows about one
            # such lib path, not both)
            outputs = [
              "out"
              "dev"
              "doc"
              "man"
            ];

            # Nix cannot resolve sibling-output checks when those outputs are already valid.
            # Remove this workaround once https://github.com/NixOS/nix/issues/16485 is fixed.
            outputChecks = lib.mapAttrs (
              _: checks:
              checks
              // {
                disallowedReferences = lib.filter (ref: !(lib.elem ref finalAttrs.outputs)) (
                  checks.disallowedReferences or [ ]
                );
              }
            ) o.outputChecks;

            postInstall = ''
              moveToOutput "bin/ecpg" "$dev"
              moveToOutput "lib/pgxs" "$dev"
              # Pretend pg_config is located in $out/bin to return correct paths, but
              # actually have it in -dev to avoid pulling in all other outputs. See the
              # pg_config.sh script's comments for details.
              moveToOutput "bin/pg_config" "$dev"
              install -c -m 755 "${pg_config}"/bin/pg_config "$out/bin/pg_config"
              wrapProgram "$dev/bin/pg_config" --argv0 "$out/bin/pg_config"

              rm "$out/bin/pg_config"
              make -C src/common pg_config.env
              substituteInPlace src/common/pg_config.env \
                --replace-fail "$out" "@out@" \
                --replace-fail "$man" "@man@"
              install -D src/common/pg_config.env "$dev/nix-support/pg_config.env"

              # postgres exposes external symbols get_pkginclude_path and similar. Those
              # can't be stripped away by --gc-sections/LTO, because they could theoretically
              # be used by dynamically loaded modules / extensions. To avoid circular dependencies,
              # references to -dev, -doc and -man are removed here. References to -lib must be kept,
              # because there is a realistic use-case for extensions to locate the /lib directory to
              # load other shared modules.
              remove-references-to -t "$dev" -t "$doc" -t "$man" "$out/bin/postgres"

              if [ -z "''${dontDisableStatic:-}" ]; then
                # Remove static libraries in case dynamic are available.
                for i in $out/lib/*.a; do
                  name="$(basename "$i")"
                  ext="${stdenv.hostPlatform.extensions.sharedLibrary}"
                  if [ -e "$out/lib/''${name%.a}$ext" ] || [ -e "''${i%.a}$ext" ]; then
                    rm "$i"
                  fi
                done
              fi
              # The remaining static libraries are libpgcommon.a, libpgport.a and related.
              # Those are only used when building e.g. extensions, so go to $dev.
              moveToOutput "lib/*.a" "$dev"
            ''
            + lib.optionalString stdenv.hostPlatform.isDarwin ''
              # The darwin specific Makefile for PGXS contains a reference to the postgres
              # binary. Some extensions (here: postgis), which are able to set bindir correctly
              # to their own output for installation, will then fail to find "postgres" during linking.
              substituteInPlace "$dev/lib/pgxs/src/Makefile.port" \
                --replace-fail '-bundle_loader $(bindir)/postgres' "-bundle_loader $out/bin/postgres"
            '';
          }
        );

  gnome2 = super.gnome2 // {
    gtksourceview = super.gtksourceview.overrideAttrs (_: {
      env = lib.optionalAttrs stdenv.cc.isGNU {
        NIX_CFLAGS_COMPILE = "-Wno-error=incompatible-pointer-types";
      };
    });
  };

  opaline = null;
  ott = super.ott.override { opaline = self.ocamlPackages.opaline; };

  h2spec = super.buildGoModule {
    pname = "h2spec";
    version = "dev";

    src = fetchFromGitHub {
      owner = "summerwind";
      repo = "h2spec";
      rev = "af83a65f0b";
      sha256 = "sha256-z06uQiImMD4nPLp4Qxka9JT9NTmY0AurnHQKhB/kM40=";
    };
    vendorHash = "sha256-YSaLOYIHgMCK2hXSDL+aoBEfOX7j6rnJ4DMWg0jhzWY=";
  };

  h3spec = haskell.lib.compose.justStaticExecutables (
    haskellPackages.callPackage (
      {
        mkDerivation,
        base,
        bytestring,
        hspec,
        hspec-core,
        http-types,
        http3,
        network,
        quic,
        tls,
        unliftio,
      }:
      mkDerivation rec {
        pname = "h3spec";
        version = "0.1.8";
        src = fetchFromGitHub {
          owner = "kazu-yamamoto";
          repo = "h3spec";
          rev = "b44e487b143a45536206773b06eb2c80cbbae28e";
          sha256 = "sha256-nH4NaxHdnf4kaCCUnJXSkjt5Wkb8qGv3d0+sVjyatXA==";
        };

        isExecutable = true;
        libraryHaskellDepends = [
          base
          bytestring
          hspec
          hspec-core
          http-types
          http3
          network
          quic
          tls
          unliftio
        ];
        executableHaskellDepends = libraryHaskellDepends;
        mainProgram = "h3spec";
        license = lib.licenses.mit;
      }
    ) { }
  );

  lib = lib // {
    inherit overlayOCamlPackages;
  };

  inherit (callPackage ../cockroachdb { })
    cockroachdb-21_1_x
    cockroachdb-21_2_x
    cockroachdb-22_x
    ;
  cockroachdb = self.cockroachdb-21_1_x;

  inherit (callPackage ../fff-cli { })
    fff-cli
    fff-mcp
    fff-nvim
    ;

  git-cow = callPackage ../git-cow { };
  tmux = callPackage ../tmux {
    tmux = super.tmux;
  };

  dune-dev = self.ocamlPackages.dune_3.overrideAttrs (_: {
    src = super.fetchFromGitHub {
      owner = "ocaml";
      repo = "dune";
      rev = "d6f1a2740ac584127105773a43283829ae7a39e7";
      hash = "sha256-tIa6mIQvhPi6B2c7aK+tq3WJkuEPiDuvRtvHkaxCC3w=";
    };
    configureFlags = [
      "--toolchains enable"
      "--pkg-build-progress enable"
      "--lock-dev-tool enable"
    ];
  });
  opam = self.ocamlPackages.opam;

  pnpm =
    let
      inherit (self)
        writeScriptBin
        runtimeShell
        nodejs_latest
        nodePackages_latest
        ;
    in
    writeScriptBin "pnpm" ''
      #!${runtimeShell}
      ${nodejs_latest}/bin/node \
        ${nodePackages_latest.pnpm}/lib/node_modules/pnpm/bin/pnpm.cjs \
        "$@"
    '';

  melange-relay-compiler =
    let
      inherit (super) rustPlatform pkg-config openssl;
      melange-relay-compiler-src = stdenv.mkDerivation {
        name = "melange-relay-compiler-src";
        src = fetchFromGitHub {
          owner = "anmonteiro";
          repo = "relay";
          rev = "a181e3adaf8849d033d0f3ea3b75723ed13e2691";
          hash = "sha256-H8KBg9PJKY2DXrCzRa3fyXN3AfmYAfitJnj8inbNcnI=";
          sparseCheckout = [ "compiler" ];
        };
        dontBuild = true;
        installPhase = ''
          mkdir $out
          cp -r ./* $out
        '';
      };
    in
    rustPlatform.buildRustPackage {
      pname = "relay";
      version = "n/a";
      src = "${melange-relay-compiler-src}/compiler";
      cargoHash = "sha256-3Y7ufcT0c4Tr5J6LlqSDPCj8WUyWg8hned5SSoq1hj4=";

      nativeBuildInputs = lib.optionals stdenv.isLinux [ pkg-config ];
      # Needed to get openssl-sys to use pkg-config.
      # Doesn't seem to like OpenSSL 3
      OPENSSL_NO_VENDOR = 1;

      buildInputs = lib.optionals stdenv.isLinux [ openssl ];

      postInstall = ''
        mv $out/bin/relay $out/bin/melange-relay-compiler
        ln -sf $out/bin/melange-relay-compiler $out/bin/melrelay
      '';
      doCheck = false;
      meta = with lib; {
        description = "Melange Relay compiler";
        homepage = "https://github.com/anmonteiro/relay";
        maintainers = [ maintainers.anmonteiro ];
      };
    };
}
// (lib.mapAttrs' (n: p: lib.nameValuePair "${n}-oc" p) {
  inherit (super)
    gmp
    libev
    lz4
    rdkafka
    sqlite
    zlib
    zstd
    readline
    ;
  pcre = callPackage ../pcre { pcre = self.pcre-oc; };
  libffi = super.libffi.overrideAttrs (_: {
    doCheck = false;
  });
  openssl = super.openssl_4_1;
  curl = super.curl.override { openssl = self.openssl-oc; };
})
