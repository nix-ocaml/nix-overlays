{
  lib,
  cacert,
  fetchFromGitHub,
  fetchurl,
  oself,
  osuper,
  makeWrapper,
  nix-eval-jobs,
}:

with oself;

{
  antithesis = buildDunePackage {
    pname = "antithesis";
    version = "0.1.0";
    minimalOCamlVersion = "5.1";
    src = fetchurl {
      url = "https://github.com/antithesishq/antithesis-sdk-ocaml/releases/download/v0.1.0/antithesis-0.1.0.tar.gz";
      hash = "sha256-hlOZOKPQFd+iDDADIs8z28R1kXpuDSWo6WjuPZCdHxc=";
    };
    propagatedBuildInputs = [
      ppx_yojson_conv_lib
      sexplib0
      yojson
    ];
    doCheck = true;
    checkInputs = [ ppx_expect ];
    meta = {
      description = "OCaml SDK for the Antithesis testing platform";
      homepage = "https://github.com/antithesishq/antithesis-sdk-ocaml";
      license = lib.licenses.mit;
    };
  };

  archi-eio = callPackage ./archi/eio.nix { };

  chatoyant = buildDunePackage {
    pname = "chatoyant";
    version = "0.19.5";
    minimalOCamlVersion = "5.3";
    src = fetchurl {
      url = "https://github.com/Anonyfox/chatoyant/releases/download/v0.19.5/chatoyant-v0.19.5.tbz";
      hash = "sha256-VJiSqXY81qTvXxgJUZZUAGhGqD9UWY2ipxszFveUCgc=";
    };
    nativeBuildInputs = [ melange ];
    buildInputs = [ ppxlib ];
    propagatedBuildInputs = [
      base64
      ca-certs
      cohttp-eio
      digestif
      domain-name
      eio
      http
      melange
      mirage-crypto-rng
      tls
      tls-eio
      uri
      x509
    ];
    doCheck = true;
    checkInputs = [ eio_main ];
    meta = {
      description = "OCaml and Melange SDK for language model providers";
      homepage = "https://github.com/Anonyfox/chatoyant";
      license = lib.licenses.mit;
    };
  };

  cohttp-eio = osuper.cohttp-eio.overrideAttrs (_: {
    postPatch = ''
      rm -rf cohttp-eio/examples
    '';
  });

  eio_linux =
    if lib.versionAtLeast ocaml.version "5.2" then
      osuper.eio_linux
    else
      # Eio 0.12 supports OCaml 5.0, and Eio 1.2 supports OCaml 5.1.
      buildDunePackage {
        pname = "eio_linux";
        inherit (eio)
          meta
          patches
          src
          version
          ;
        minimalOCamlVersion = "5.0";
        dontStrip = true;
        propagatedBuildInputs = [
          eio
          fmt
          logs
          uring
        ];
      };

  eio_windows = buildDunePackage {
    pname = "eio_windows";
    inherit (eio) src version;
    buildInputs = [ dune-configurator ];
    propagatedBuildInputs = [
      eio
      fmt
    ];
  };

  eio-trace = buildDunePackage {
    pname = "eio-trace";
    version = "0.4";
    src = builtins.fetchurl {
      url = "https://github.com/ocaml-multicore/eio-trace/releases/download/v0.4/eio-trace-0.4.tbz";
      sha256 = "1bry9v9c0izz5slhq11q7jgzg6myajfsvx3sg9h2zmcj9irr1xg5";
    };
    propagatedBuildInputs = [
      eio_main
      lablgtk3
      processor
      cmdliner
    ];
  };

  graphql-eio = buildDunePackage {
    pname = "graphql-eio";
    inherit (graphql_parser) src version;
    propagatedBuildInputs = [
      eio_main
      graphql
    ];
  };

  itf-ocaml = buildDunePackage {
    pname = "itf-ocaml";
    version = "0.2.1";
    minimalOCamlVersion = "5.3";
    src = fetchurl {
      url = "https://github.com/Mimosa-Grove/itf-ocaml/archive/refs/tags/0.2.1.tar.gz";
      hash = "sha256-ZvB7KJNhj/nenp3f7tu2zH/Dwg92ceaVUF2kqWMpuQY=";
    };
    doCheck = true;
    meta = {
      description = "OCaml library for reading and writing ITF traces";
      homepage = "https://github.com/Mimosa-Grove/itf-ocaml";
      license = lib.licenses.agpl3Plus;
    };
  };

  kafka-eio = buildDunePackage {
    pname = "kafka-eio";
    inherit (kafka) hardeningDisable version src;
    propagatedBuildInputs = [
      eio
      kafka
    ];
  };

  kcas = callPackage ./kcas { };
  kcas_data = callPackage ./kcas/data.nix { };

  lambda-runtime = callPackage ./lambda-runtime { };
  vercel = callPackage ./lambda-runtime/vercel.nix { };

  lwt_domain = callPackage ./lwt/domain.nix { };

  lwt_eio =
    if lib.versionAtLeast ocaml.version "5.1" then
      osuper.lwt_eio
    else
      callPackage ./eio/lwt_eio.nix { };

  moonpool = buildDunePackage {
    pname = "moonpool";
    version = "0.7";
    src = builtins.fetchurl {
      url = "https://github.com/c-cube/moonpool/releases/download/v0.7/moonpool-0.7.tbz";
      sha256 = "058vqpza66z5687n90s18pzn1cnvkwv3mphlc1zsnc0541sgk8f4";
    };

    propagatedBuildInputs = [
      either
      picos_std
    ];
    doCheck = false;
    nativeCheckInputs = [ mdx ];
    checkInputs = [
      mdx
      qcheck-core
      trace
      trace-tef
    ];
  };

  carl = callPackage ./piaf/carl.nix { };

  neo4j_bolt_eio = buildDunePackage {
    pname = "neo4j_bolt_eio";
    inherit (neo4j_packstream) version src;
    minimalOCamlVersion = "5.1";
    propagatedBuildInputs = [
      neo4j_bolt_common
      neo4j_packstream
      ca-certs
      domain-name
      eio
      eio_main
      ipaddr
      mirage-crypto-rng
      tls
      tls-eio
      x509
      yojson
    ];
    doCheck = true;
    checkInputs = [
      alcotest
      cacert
      ptime
    ];
    meta = neo4j_packstream.meta // {
      description = "Neo4j Bolt client for Eio";
    };
  };

  nix-ci-build = buildDunePackage {
    pname = "nix-ci-build";
    version = "n/a";
    minimalOCamlVersion = "5.1";
    src = fetchFromGitHub {
      owner = "nix-ocaml";
      repo = "nix-ci-build";
      rev = "8554831f393b6a32abe50e6f5027a32c5347d0e7";
      hash = "sha256-g0gbOSsuM9L8mEulCPeuRNE0pc8ZA/MuxupFvB85Pgs=";
    };

    nativeBuildInputs = [ makeWrapper ];
    doCheck = false;
    buildInputs = [ nix-eval-jobs ];
    propagatedBuildInputs = [
      cmdliner
      eio_main
      logs
      fmt
      yojson
    ];
    postInstall =
      let
        path = lib.makeBinPath [ nix-eval-jobs ];
      in
      ''
        wrapProgram "$out/bin/nix-ci-build" --prefix PATH : ${path} \
          --set NIX_CI_BUILD_NIX_EVAL_JOBS_VERSION ${lib.escapeShellArg nix-eval-jobs.version}
      '';
  };

  otterface =
    if lib.versions.majorMinor ocaml.version == "5.5" then
      buildDunePackage {
        pname = "otterface";
        version = "0.1.1";
        src = fetchurl {
          url = "https://github.com/tarides/otterface/archive/refs/tags/v0.1.1.tar.gz";
          hash = "sha256-MVhIGsyCv/bweGSh2EI82Yn22L2EaYX0XJ626xGJkYM=";
        };
        buildInputs = [ cmdliner ];
        doCheck = true;
        meta = {
          description = "Infer the external dependencies of OCaml modules and mock signatures";
          homepage = "https://github.com/tarides/otterface";
          license = lib.licenses.isc;
          mainProgram = "otterface";
        };
      }
    else
      null;

  picos = buildDunePackage {
    pname = "picos";
    version = "0.6.0";
    src = fetchFromGitHub {
      owner = "ocaml-multicore";
      repo = "picos";
      rev = "5d7e5581462babc241d577eddc84aeceecbb2073";
      hash = "sha256-1t8wGgAfv4MpZSQSza2y5EUPvKAkcADuYdEE5NeUr9w=";
    };

    propagatedBuildInputs = [
      backoff
      thread-local-storage
    ];
  };

  picos_aux = buildDunePackage {
    pname = "picos_aux";
    inherit (picos) src version;
    propagatedBuildInputs = [
      backoff
      multicore-magic
    ];
  };

  picos_std = buildDunePackage {
    pname = "picos_std";
    inherit (picos) src version;
    propagatedBuildInputs = [
      picos
      picos_aux
      backoff
      multicore-magic
    ];
  };

  picos_io = buildDunePackage {
    pname = "picos_io";
    inherit (picos) src version;
    propagatedBuildInputs = [
      picos_aux
      picos_std
      backoff
      mtime
      multicore-magic
      psq
    ];
  };

  picos_lwt = buildDunePackage {
    pname = "picos_lwt";
    inherit (picos) src version;
    propagatedBuildInputs = [
      picos_aux
      picos_std
      lwt
    ];
  };

  picos_mux = buildDunePackage {
    pname = "picos_mux";
    inherit (picos) src version;
    propagatedBuildInputs = [
      picos_aux
      picos_std
      multicore-magic
      backoff
    ];
  };

  ppx_antithesis =
    if lib.versionAtLeast ppxlib.version "0.36" then
      buildDunePackage {
        pname = "ppx_antithesis";
        inherit (antithesis) version src;
        minimalOCamlVersion = "5.1";
        # Before OCaml 5.4, use ppxlib's labeled tuple encoding in expansion
        # tests and omit the labeled field from the compiled format test.
        patches = lib.optional (lib.versionOlder ocaml.version "5.4") ./ppx_antithesis-ocaml-5.3.patch;
        propagatedBuildInputs = [
          antithesis
          ppxlib
        ];
        doCheck = true;
        checkInputs = [
          ppx_expect
          ppx_sexp_conv
          ppx_yojson_conv
        ];
        meta = antithesis.meta // {
          description = "PPX syntax for Antithesis assertions, guidance and events";
        };
      }
    else
      null;

  ppx_rapper_eio = callPackage ./ppx_rapper/eio.nix { };

  quint-checktrace = buildDunePackage {
    pname = "quint-checktrace";
    version = "0.2.7";
    minimalOCamlVersion = "5.3";
    src = fetchurl {
      url = "https://github.com/Mimosa-Grove/quint-checktrace/archive/refs/tags/v0.2.7.tar.gz";
      hash = "sha256-+KrREKrbE1EG7GEbrHQdUqWQ3yteWVRvgn5h7XEvsis=";
    };
    buildInputs = [ itf-ocaml ];
    doCheck = true;
    checkInputs = [
      alcotest
      qcheck-core
    ];
    meta = {
      description = "Check execution traces against a Quint specification";
      homepage = "https://github.com/Mimosa-Grove/quint-checktrace";
      license = lib.licenses.agpl3Plus;
      mainProgram = "quint-checktrace";
    };
  };

  runtime_events_tools = buildDunePackage {
    pname = "runtime_events_tools";
    version = "0.5.5";
    src = fetchurl {
      url = "https://github.com/tarides/runtime_events_tools/archive/refs/tags/0.5.5.tar.gz";
      hash = "sha256-DUCu3xU5MqSmEa+xW+HIBQxFc8Jv6VY70q4ldm+Ch2k=";
    };
    buildInputs = [ dune-configurator ];
    propagatedBuildInputs = [
      bytesrw
      cmdliner
      hdr_histogram
      jsont
    ];
  };

  runtime_events_tools_bare = buildDunePackage {
    pname = "runtime_events_tools_bare";
    inherit (runtime_events_tools) src version;
    propagatedBuildInputs = [ cmdliner ];
  };

  tar-eio = buildDunePackage {
    pname = "tar-eio";
    inherit (tar) version src;
    propagatedBuildInputs = [
      tar
      eio
    ];
  };

  thread-local-storage = buildDunePackage {
    pname = "thread-local-storage";
    version = "0.2";
    src = builtins.fetchurl {
      url = "https://github.com/c-cube/thread-local-storage/releases/download/v0.2/thread-local-storage-0.2.tbz";
      sha256 = "0j83gv6iwx6w1iq6jf5pvbzh7lf45riiw53nzhzrk7vzs0g2p3m6";
    };
  };

  wayland = osuper.wayland.overrideAttrs (old: {
    postPatch =
      (old.postPatch or "")
      + lib.optionalString (lib.versionAtLeast ocaml.version "5.6") ''
        substituteInPlace lib/wayland.ml \
          --replace-fail \
            'let callback fn = object
          inherit [_] Wayland_client.Wl_callback.v1
          method on_done ~callback_data = fn callback_data
        end' \
            'let callback fn =
          (object
            inherit [[`V1]] Wayland_client.Wl_callback.v1
            method on_done ~callback_data = fn callback_data
          end :> [`V1] Wayland_client.Wl_callback.v1)'
      '';
  });

  httpun-ws-eio = callPackage ./httpun-ws/eio.nix { };
}
