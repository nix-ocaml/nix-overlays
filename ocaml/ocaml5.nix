{
  lib,
  cacert,
  fetchFromGitHub,
  fetchurl,
  oself,
  osuper,
  stdenv,
  makeWrapper,
  nix-eval-jobs,
}:

with oself;

{
  a2a-client = buildDunePackage {
    pname = "a2a-client";
    version = "0.5.1";
    src = fetchurl {
      url = "https://github.com/TaisonTsukada/a2a-ocaml/releases/download/v0.5.1/a2a-client-0.5.1.tar.gz";
      hash = "sha256-BT7Pgrpuxb65I0m5IxRCh0427Nu3bGCP6TdY1FhVdpU=";
    };
    minimalOCamlVersion = "5.2";
    propagatedBuildInputs = [
      base64
      ca-certs
      cohttp
      cohttp-eio
      cstruct
      domain-name
      eio
      eio_main
      http
      ipaddr
      logs
      mirage-crypto-rng
      mtime
      ptime
      tls
      tls-eio
      uri
      uuidm
      x509
      yojson
    ];
    checkInputs = [
      alcotest
      qcheck-alcotest
      qcheck-core
    ];
    # The mock server in the tests uses the Cohttp 6 API.
    doCheck = lib.versionOlder cohttp-eio.version "7";
    meta = {
      description = "Agent2Agent protocol client for Eio";
      homepage = "https://github.com/TaisonTsukada/a2a-ocaml";
      license = lib.licenses.mit;
    };
  };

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

  celestine = buildDunePackage {
    pname = "celestine";
    version = "0.10.2";
    src = fetchurl {
      url = "https://github.com/Anonyfox/celestine/archive/refs/tags/v0.10.2.tar.gz";
      hash = "sha256-+OP2UCsycs4b/3B38v2KZRuRbCufGcwLr1SjiprJjzc=";
    };
    minimalOCamlVersion = "5.3";
    doCheck = true;
    checkInputs = [ yojson ];
    meta = {
      description = "Astronomical positions, events and charts";
      homepage = "https://anonyfox.github.io/celestine";
      license = lib.licenses.mit;
    };
  };

  chatoyant = buildDunePackage {
    pname = "chatoyant";
    version = "0.20.0";
    minimalOCamlVersion = "5.3";
    src = fetchurl {
      url = "https://github.com/Anonyfox/chatoyant/releases/download/v0.20.0/chatoyant-v0.20.0.tbz";
      hash = "sha256-L0FiLiPiXaKaKzfTRZ6C6AQUgRp8MLJQ1+Gm5y6rkdI=";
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

  everforge = buildDunePackage {
    pname = "everforge";
    version = "0.1.0";
    src = fetchurl {
      url = "https://github.com/Anonyfox/everforge/releases/download/v0.1.0/everforge-0.1.0.tar.gz";
      hash = "sha256-1lskeyPzOo7dtoFVeEzM96/gwfs4CyzYYn3yz1NvwOw=";
    };
    minimalOCamlVersion = "5.3";
    propagatedBuildInputs = [ dune-site ];
    doCheck = true;
    meta = {
      description = "Game data, rules and character sheets for World of Warcraft Forever";
      homepage = "https://github.com/Anonyfox/everforge";
      license = lib.licenses.mit;
    };
  };

  graphql-eio = buildDunePackage {
    pname = "graphql-eio";
    inherit (graphql_parser) src version;
    propagatedBuildInputs = [
      eio_main
      graphql
    ];
  };

  hunt = buildDunePackage {
    pname = "hunt";
    version = "0.1.3";
    src = fetchurl {
      url = "https://github.com/fennec-ml/hunt/releases/download/0.1.3/hunt-0.1.3.tar.gz";
      hash = "sha256-h5gZw8ak9vsoVWWjRei0XldHTUIRGm2e37jFBw82WQQ=";
    };
    minimalOCamlVersion = "5.2";
    propagatedBuildInputs = [
      base64
      digestif
      domain-name
      eio
      eio_main
      mirage-crypto-rng
      ppxlib_gt_0_37
      qcheck-core
      re
      tls
      tls-eio
      yojson
    ];
    doCheck = true;
    checkInputs = [
      ptime
      x509
    ];
    # These integration tests discover browsers outside the build in /Applications.
    preCheck = lib.optionalString stdenv.hostPlatform.isDarwin ''
      rm test/live/{browser_test,time_test}.ml
    '';
    meta = {
      description = "Unit tests, property tests and a test runner for OCaml";
      platforms = lib.platforms.unix;
      homepage = "https://github.com/fennec-ml/hunt";
      license = lib.licenses.mit;
    };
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
      rev = "1af8db864b80417d320668ed2067bb8e8490b2bf";
      hash = "sha256-Aq3BWRBx6RfHcys3WgunZq0s6+k7Bf2DIxMLgWdi6KQ=";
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

  multicont = buildDunePackage {
    pname = "multicont";
    version = "1.0.4";
    src = fetchurl {
      url = "https://github.com/dhil/ocaml-multicont/releases/download/v1.0.4/multicont-1.0.4.tbz";
      hash = "sha256-sAmgRNgFRTeMxheyQAZFzuRSF1ooQkL9T3iJ3R9zjgs=";
    };
    minimalOCamlVersion = "5.2";
    buildInputs = [ dune-configurator ];
    doCheck = true;
    meta = {
      description = "Multi-shot continuations for OCaml";
      homepage = "https://github.com/dhil/ocaml-multicont";
      license = lib.licenses.mit;
    };
  };

  odoc-driver = buildDunePackage {
    pname = "odoc-driver";
    inherit (odoc) version src;
    minimalOCamlVersion = "5.1";
    nativeBuildInputs = [
      makeWrapper
      odoc
      odoc-md
      sherlodoc
    ];
    # The driver uses separately installed tools, outside its Dune workspace.
    postPatch = ''
      substituteInPlace src/driver/bin/dune \
        --replace-fail '(package odoc)' '%{bin:odoc}' \
        --replace-fail '(package odoc-md)' '%{bin:odoc-md}'
    '';
    postFixup = ''
      for driver in "$out"/bin/odoc_driver*; do
        wrapProgram "$driver" --prefix PATH : "${
          lib.makeBinPath [
            odoc
            odoc-md
            sherlodoc
          ]
        }"
      done
    '';
    buildInputs = [ ppx_sexp_conv ];
    propagatedBuildInputs = [
      bos
      cmdliner
      eio_main
      findlib
      fpath
      logs
      opam-format
      progress
      sexplib
      yojson
    ];
    meta = {
      inherit (odoc.meta) homepage license changelog;
      description = "Driver for generating documentation for installed OCaml packages";
      mainProgram = "odoc_driver";
    };
  };

  otterface =
    if lib.versions.majorMinor ocaml.version == "5.5" then
      buildDunePackage {
        pname = "otterface";
        version = "0.1.3";
        src = fetchurl {
          url = "https://github.com/tarides/otterface/archive/refs/tags/v0.1.3.tar.gz";
          hash = "sha256-4TT1n+ZE4xjLEx2lN5GNDzY081OznkK2folcvmYgS+0=";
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

  silk = buildDunePackage {
    pname = "silk";
    version = "0.1.0";
    src = fetchurl {
      url = "https://github.com/KavanPrice/silk/archive/refs/tags/v0.1.0.tar.gz";
      hash = "sha256-6Zsv3pzFwfnim4NEYuWpwkuvIMmgmBe5cVkNiYSY4jc=";
    };
    minimalOCamlVersion = "5.0";
    propagatedBuildInputs = [
      angstrom
      ca-certs
      domain-name
      eio
      mirage-crypto-rng
      tls-eio
    ];
    doCheck = true;
    meta = {
      description = "MQTT client for Eio";
      homepage = "https://github.com/KavanPrice/silk";
      license = lib.licenses.mit;
    };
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

  yescrypt = buildDunePackage {
    pname = "yescrypt";
    version = "0.1.2";
    src = fetchurl {
      url = "https://github.com/khalidbelk/ocaml-yescrypt/archive/refs/tags/0.1.2.tar.gz";
      hash = "sha256-GffWvWjRMc9eeNpbB7vDcthWcsTRB407twqZXMaaLQs=";
    };
    minimalOCamlVersion = "5.0";
    propagatedBuildInputs = [ ctypes ];
    doCheck = true;
    checkInputs = [ ounit2 ];
    meta = {
      description = "OCaml bindings for the Yescrypt key derivation function";
      homepage = "https://github.com/khalidbelk/ocaml-yescrypt";
      license = lib.licenses.asl20;
    };
  };

  httpun-ws-eio = callPackage ./httpun-ws/eio.nix { };
}
// lib.optionalAttrs (lib.versionAtLeast osuper.ocaml.version "5.3") (
  let
    ffmpeg-base = {
      version = "2.0.0";
      src = fetchurl {
        url = "https://github.com/savonet/ocaml-ffmpeg/archive/refs/tags/v2.0.0.tar.gz";
        hash = "sha256-L+sK7CmlWxIccE4qeonss4e5uvNCkAtqbTdRQ2wXHY8=";
      };
      meta = osuper.ffmpeg.meta // {
        changelog = "https://github.com/savonet/ocaml-ffmpeg/blob/v2.0.0/CHANGES";
      };
    };
  in
  lib.genAttrs [
    "ffmpeg"
    "ffmpeg-av"
    "ffmpeg-avcodec"
    "ffmpeg-avdevice"
    "ffmpeg-avfilter"
    "ffmpeg-avutil"
    "ffmpeg-swresample"
    "ffmpeg-swscale"
  ] (name: osuper.${name}.override { inherit ffmpeg-base; })
)
