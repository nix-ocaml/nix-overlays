{
  path,
  bzip2,
  cacert,
  bash,
  buildPackages,
  cmake,
  fetchpatch,
  fetchurl,
  fetchFromBitbucket,
  fetchFromGitHub,
  fetchFromGitLab,
  fzf,
  git,
  jq,
  krb5,
  lib,
  libcxx,
  libvirt,
  libpq,
  libev-oc,
  libffi-oc,
  linuxHeaders,
  llvmPackages,
  lz4-oc,
  net-snmp,
  nettle,
  nettle_3 ? nettle,
  nix-eval-jobs,
  pcre-oc,
  sqlite-oc,
  makeWrapper,
  darwin,
  stdenv,
  super-opam,
  super-opaline,
  gmp-oc,
  openssl-oc,
  oniguruma-lib,
  ocsigen-i18n,
  pam,
  pkg-config,
  lmdb,
  curl-oc,
  libsodium,
  cairo,
  gtk2,
  xen,
  rdkafka-oc,
  zlib-oc,
  zstd-oc,
  mercurial,
  gnutar,
  coreutils,
}:

oself: osuper:

let
  nativeCairo = cairo;
  nativeGit = git;
  lmdb-pkg = lmdb;
  disableTests =
    d:
    d.overrideAttrs (_: {
      doCheck = false;
    });

  # ocaml-git still uses the Carton 0.7 API.
  carton_0_7 = osuper.carton.overrideAttrs (_: {
    version = "0.7.2";
    src = builtins.fetchurl {
      url = "https://github.com/robur-coop/carton/releases/download/0.7.2/carton-0.7.2.tbz";
      sha256 = "14mndljn8a375mgb4r83ynqa17kca5sxkj8gv5ycxn2d8iamhya6";
    };
    patches = [ ];
  });
  carton_lwt_0_7 = osuper.carton-lwt.override { carton = carton_0_7; };

  # Jane Street
  janePackage_0_16 = oself.callPackage (
    path + "/pkgs/development/ocaml-modules/janestreet/janePackage_0_16.nix"
  ) { };
  janePackage_0_17 = oself.callPackage (
    path + "/pkgs/development/ocaml-modules/janestreet/janePackage_0_17.nix"
  ) { };

  janeStreet_0_16 = import ./janestreet-0.16.nix {
    self = oself;
    openssl = openssl-oc;
    postgresql = libpq;
    inherit
      bash
      fetchpatch
      fzf
      lib
      krb5
      linuxHeaders
      pam
      net-snmp
      path
      stdenv
      ;
    zstd = zstd-oc;
  };
  janeStreet_0_17 = import ./janestreet-0.17.nix {
    self = oself;
    openssl = openssl-oc;
    postgresql = libpq;
    inherit
      bash
      fetchFromGitHub
      fzf
      lib
      linuxHeaders
      pam
      net-snmp
      stdenv
      ;
    zstd = zstd-oc;
  };

in

with oself;

{
  janePackage = if lib.versionAtLeast ocaml.version "5.1" then janePackage_0_17 else janePackage_0_16;
  janeStreet = if lib.versionAtLeast ocaml.version "5.1" then janeStreet_0_17 else janeStreet_0_16;
  ocaml-crunch = crunch;

  adapton = buildDunePackage {
    pname = "adapton";
    version = "0.4.0";
    minimalOCamlVersion = "4.14";
    src = fetchurl {
      url = "https://github.com/Adapton/adapton-ml/archive/refs/tags/v0.4.0.tar.gz";
      hash = "sha256-KtI+KNTi78pcxSWcni0pwOT3g58drcYYOEzHWmi613U=";
    };
    doCheck = true;
    meta = {
      description = "Demand-driven incremental computation for OCaml";
      homepage = "https://adapton.org";
      license = lib.licenses.asl20;
    };
  };

  afl-persistent = buildDunePackage {
    pname = "afl-persistent";
    version = "1.4";
    src = fetchurl {
      url = "https://github.com/stedolan/ocaml-afl-persistent/archive/refs/tags/v1.4.tar.gz";
      hash = "sha256-TipHAbWEt/wn+N8zuzRbZToo0HM+z1xm7jy7z/P9FVc=";
    };
    minimalOCamlVersion = "4.05";
    inherit (osuper.afl-persistent) meta;
  };

  alcobar = osuper.alcobar.overrideAttrs (old: {
    version = "0.5.1";
    src = fetchurl {
      url = "https://github.com/samoht/alcobar/releases/download/v0.5.1/alcobar-0.5.1.tbz";
      hash = "sha256-bTJmOYKicx9pwvBAbvd2KnCOXfTN1l2fFBJoxzxXlPM=";
    };
    minimalOCamlVersion = "4.11";
    nativeCheckInputs = (old.nativeCheckInputs or [ ]) ++ [ mdx ];
    checkInputs = old.checkInputs ++ [
      astring
      re
      uutf
      mdx
    ];
  });

  alsa = osuper.alsa.overrideAttrs (old: {
    version = "0.3.1";
    src = fetchurl {
      url = "https://github.com/savonet/ocaml-alsa/archive/refs/tags/v0.3.1.tar.gz";
      hash = "sha256-fA0MsfXrzs3l3EcBTkFDjExl+AiGO5a0wctnhf+IgLo=";
    };
    minimalOCamlVersion = "4.14";
    nativeBuildInputs = old.nativeBuildInputs ++ [ pkg-config ];
  });

  ao = osuper.ao.overrideAttrs (old: {
    version = "0.2.5";
    src = fetchurl {
      url = "https://github.com/savonet/ocaml-ao/archive/refs/tags/v0.2.5.tar.gz";
      hash = "sha256-SEogC00/dWK46E7X/SPaZWCmjrDse6zR2u8YJZgCA3o=";
    };
    minimalOCamlVersion = "4.14";
    nativeBuildInputs = old.nativeBuildInputs ++ [ pkg-config ];
  });

  angstrom = osuper.angstrom.overrideAttrs (_: {
    src = fetchFromGitHub {
      owner = "anmonteiro";
      repo = "angstrom";
      rev = "8239888a57111fdff10e15e16bdf194d5524a3a9";
      hash = "sha256-SQJs2GE7t0jL2jF1vNF8rbK1hN0Bhgn2WfS6//me6Ww=";
    };
    # Alcotest 1.10's new test function shadows the local testable.
    postPatch = ''
      substituteInPlace lib_test/test_angstrom.ml \
        --replace-fail 'Alcotest.(check (result test string))' \
          '(Alcotest.check (Alcotest.result test Alcotest.string))'
    '';
    checkInputs = [ alcotest ];
  });

  archi = callPackage ./archi { };
  archi-lwt = callPackage ./archi/lwt.nix { };
  archi-async = callPackage ./archi/async.nix { };
  async-uri = buildDunePackage (
    {
      pname = "async-uri";
      version = "0.4.0";
      src = builtins.fetchurl {
        url = "https://github.com/vbmithr/async-uri/releases/download/0.4.0/async-uri-0.4.0.tbz";
        sha256 = "16hz01g42aj0zvjqjadg3x4j1jvd279c4vbc2f6zcjvm0dzmlbs0";
      };
      propagatedBuildInputs = [
        async_ssl
        uri
        uri-sexp
      ];
    }
    // lib.optionalAttrs (lib.versionAtLeast ocaml.version "5.1") {
      version = "0.6.0";
      src = fetchurl {
        url = "https://github.com/vbmithr/async-uri/releases/download/0.6.0/async-uri-0.6.0.tbz";
        hash = "sha256-dLfzZWNBjitxfos13RedJV0k8Kdc6qZXf9WroCXJxk0=";
      };
      nativeBuildInputs = [ pkg-config ];
      buildInputs = [ ppx_jane ];
      propagatedBuildInputs = [
        async
        async_ssl
        core
        core_unix
        openssl-oc
        logs
        uri
        uri-sexp
      ];
    }
  );

  atdgen = disableTests osuper.atdgen;
  atdts = buildDunePackage {
    pname = "atdts";
    inherit (atdgen-codec-runtime) version src;
    propagatedBuildInputs = [
      atd
      cmdliner
    ];
  };

  multiformats = buildDunePackage {
    pname = "multiformats";
    version = "dev";
    src = fetchFromGitHub {
      owner = "crackcomm";
      repo = "ocaml-multiformats";
      rev = "380208ded45bc33cfadc5de6709846b3a8b84615";
      sha256 = "sha256-OuGBf8LdoiuC9OkTObwP5sgT6LXVtdTCsPbg8T1OHt8=";
    };
    propagatedBuildInputs = [
      ppx_jane
      ppx_deriving
      core_kernel
      stdint
      digestif
    ];
  };

  bap = callPackage (path + "/pkgs/development/ocaml-modules/bap") {
    inherit (llvmPackages) llvm;
  };

  batteries = osuper.batteries.overrideAttrs (_: {
    postPatch = ''
      substituteInPlace src/batArray.mli \
        --replace-fail \
          "val modify : ('a -> 'a) -> 'a array -> unit" \
          $'##V>=5.6##val fold_left2 : (\'acc -> \'a -> \'b -> \'acc) -> \'acc -> \'a array -> \'b array -> \'acc\n##V>=5.6##val fold_right2 : (\'a -> \'b -> \'acc -> \'acc) -> \'a array -> \'b array -> \'acc -> \'acc\n\nval modify : (\'a -> \'a) -> \'a array -> unit'
      substituteInPlace src/batList.ml \
        --replace-fail \
          '##V>=4.10##let concat_map = List.concat_map' \
          $'##V>=4.10##let concat_map = List.concat_map\n##V>=5.6##let append_map = List.append_map\n##V>=5.6##let rev_append_map = List.rev_append_map'
      substituteInPlace src/batList.mli \
        --replace-fail \
          "val concat : 'a list list -> 'a list" \
          $'##V>=5.6##val append_map : (\'a -> \'b) -> \'a list -> \'b list -> \'b list\n##V>=5.6##val rev_append_map : (\'a -> \'b) -> \'a list -> \'b list -> \'b list\n\nval concat : \'a list list -> \'a list'
      substituteInPlace src/batSeq.ml \
        --replace-fail \
          '##V>=4.14##let ints                   = Stdlib.Seq.ints' \
          $'##V>=4.14##let ints                   = Stdlib.Seq.ints\n##V>=5.6##let ints_in_range          = Stdlib.Seq.ints_in_range'
      substituteInPlace src/batSeq.mli \
        --replace-fail \
          "##V>=5.1##val find_index : ('a -> bool) -> 'a t -> int option" \
          $'##V>=5.6##val ints_in_range : first:int -> last:int -> int t\n\n##V>=5.1##val find_index : (\'a -> bool) -> \'a t -> int option'
      substituteInPlace src/batString.mli \
        --replace-fail \
          '##V>=5.5##val drop_last : int -> string -> string' \
          $'##V>=5.5##val drop_last : int -> string -> string\n##V>=5.6##val drop_prefix : prefix:string -> string -> string option\n##V>=5.6##val drop_suffix : suffix:string -> string -> string option'
      substituteInPlace src/batSys.mli \
        --replace-fail \
          'external is_directory : string -> bool = "caml_sys_is_directory"' \
          $'##V>=5.6##external filepath_exists : string -> bool = "caml_sys_filepath_exists"\n\nexternal is_directory : string -> bool = "caml_sys_is_directory"'
      substituteInPlace src/batResult.ml \
        --replace-fail \
          '##V>=5.4##let retract = Stdlib.Result.retract' \
          $'##V>=5.4##let retract = Stdlib.Result.retract\n##V>=5.6##let try_value = Stdlib.Result.try_value'
      substituteInPlace src/batResult.mli \
        --replace-fail \
          "##V>=5.4##val retract : ('a, 'a) result -> 'a" \
          $'##V>=5.4##val retract : (\'a, \'a) result -> \'a\n##V>=5.6##val try_value : (\'a, \'e) result -> (\'e -> (\'a, \'e) result) -> (\'a, \'e) result'
      substituteInPlace src/batMap.ml src/batMap.mli \
        --replace-fail \
          "##V>=5.5##val is_singleton : 'a t -> bool" \
          $'##V>=5.5##val is_singleton : \'a t -> bool\n##V>=5.6##val singleton_to_binding : \'a t -> (key * \'a) option'
      substituteInPlace src/batSet.ml src/batSet.mli \
        --replace-fail \
          '  val is_singleton: t -> bool' \
          $'  val is_singleton: t -> bool\n##V>=5.6##  val singleton_to_elt: t -> elt option'
      substituteInPlace src/batSplay.ml \
        --replace-fail \
          '  (*  let kcmp (j, _) (k, _) = Ord.compare j k*)' \
          $'##V>=5.6##  let singleton_to_binding m =\n##V>=5.6##    match sget m with\n##V>=5.6##    | Node (Empty, binding, Empty) -> Some binding\n##V>=5.6##    | Empty | Node _ -> None\n\n  (*  let kcmp (j, _) (k, _) = Ord.compare j k*)'
      ${lib.optionalString (lib.versionAtLeast ocaml.version "5.6") ''
        substituteInPlace src/batInt32.ml src/batInt32.mli \
          --replace-fail \
            $'"caml_int32_to_float"\n##V>=4.3## "caml_int32_to_float_unboxed" [@@unboxed] [@@noalloc]' \
            '"%int32_to_float"'
        substituteInPlace src/batInt64.ml src/batInt64.mli \
          --replace-fail \
            $'"caml_int64_of_float"\n##V>=4.3## "caml_int64_of_float_unboxed" [@@unboxed] [@@noalloc]' \
            '"%int64_of_float"' \
          --replace-fail \
            $'"caml_int64_to_float"\n##V>=4.3## "caml_int64_to_float_unboxed" [@@unboxed] [@@noalloc]' \
            '"%int64_to_float"'
        substituteInPlace src/batNativeint.ml src/batNativeint.mli \
          --replace-fail \
            $'"caml_nativeint_of_float"\n##V>=4.3## "caml_nativeint_of_float_unboxed" [@@unboxed] [@@noalloc]' \
            '"%nativeint_of_float"' \
          --replace-fail \
            $'"caml_nativeint_to_float"\n##V>=4.3## "caml_nativeint_to_float_unboxed" [@@unboxed] [@@noalloc]' \
            '"%nativeint_to_float"'
      ''}
    '';
  });

  bechamel = buildDunePackage {
    pname = "bechamel";
    version = "0.5.0";

    src = builtins.fetchurl {
      url = "https://github.com/mirage/bechamel/releases/download/v0.5.0/bechamel-0.5.0.tbz";
      sha256 = "0s68bsfa4j8y69pfxlylc9qrfkgrifc849rmcyh2x9jz752ab6ig";
    };
    propagatedBuildInputs = [ fmt ];
  };

  bigarray-overlap = osuper.bigarray-overlap.overrideAttrs (o: {
    postPatch = ''
      substituteInPlace ./freestanding/Makefile --replace-fail "pkg-config" "\$(PKG_CONFIG)"
    '';
  });

  biotk = osuper.biotk.overrideAttrs (o: {
    version = "0.4";
    src = fetchurl {
      url = "https://github.com/pveber/biotk/releases/download/v0.4/biotk-0.4.tbz";
      hash = "sha256-+yijCw1M+7qzoJyMm6NCW74M64lZgGD3Zmtp0NNT7gI=";
    };
    buildInputs = [
      ppxlib
      ppx_compare
      ppx_csv_conv
      ppx_deriving
      ppx_expect
      ppx_fields_conv
      ppx_inline_test
      ppx_let
      ppx_sexp_conv
    ];
    propagatedBuildInputs = [
      angstrom-unix
      binning
      camlzip
      core
      core_kernel
      core_unix
      csvfields
      fmt
      gsl
      otfm
      rresult
      tyxml
      uri
      vg
    ];
  });

  bisect_ppx = osuper.bisect_ppx.overrideAttrs (o: {
    # melange support
    src = fetchFromGitHub {
      owner = "anmonteiro";
      repo = "bisect_ppx";
      rev = "04b34efa9236d2e771dcdd7b75a3804a2d3f3710";
      hash = "sha256-OYtrPIAYHvom5C1WsaM1DdxH34srPe0un3HNPIslBdg=";
    };
    patches = [ ];
    buildInputs = [ ];
    nativeBuildInputs = o.nativeBuildInputs ++ [ melange ];
    propagatedBuildInputs = [
      ppxlib_gt_0_37
      cmdliner
      melange
    ];
  });

  bstr = osuper.bstr.overrideAttrs (_: {
    minimalOCamlVersion = "4.14";
  });

  buildDunePackage =
    arg:
    let
      add = attrs: attrs // { DUNE_CACHE = "disabled"; };
    in
    (osuper.buildDunePackage.override {
      dune_2 = dune;
      dune_3 = dune;
    })
      (if builtins.isFunction arg then (final: add (arg final)) else add arg);

  brisk-reconciler = buildDunePackage {
    pname = "brisk-reconciler";
    version = "1.0.0-alpha1";
    src = fetchFromGitHub {
      owner = "briskml";
      repo = "brisk-reconciler";
      tag = "v1.0.0-alpha1";
      hash = "sha256-Xj6GGsod3lnEEjrzPrlHwQAowq66uz8comlhpWK888k=";
    };
    propagatedBuildInputs = [ ppxlib ];
    postPatch = ''
      substituteInPlace src/hooks.ml{,i} --replace-fail "effect" "effect_"
    '';
  };

  bz2 = buildDunePackage {
    pname = "bz2";
    version = "0.7.0-dev";
    src = fetchFromGitLab {
      owner = "irill";
      repo = "camlbz2";
      rev = "c07b3756f15953daa1b1e13c0beecaeb5cb20813";
      hash = "sha256-uutrrvEE82h8no3JhtY1JEKyGLVT5suddxR1SYdAB6A=";
    };

    propagatedBuildInputs = [
      stdlib-shims
      bzip2
    ];

    meta = with lib; {
      description = "OCaml bindings for the libbz2 (AKA, bzip2) (de)compression library";
      downloadPage = "https://gitlab.com/irill/camlbz2";
      license = licenses.lgpl21;
      maintainers = [ ];
    };
  };

  camlid = buildDunePackage {
    pname = "camlid";
    version = "0.3";
    minimalOCamlVersion = "4.14";
    src = fetchurl {
      url = "https://github.com/bobot/camlid/releases/download/0.3/camlid-0.3.tbz";
      hash = "sha256-CGZVIDbEUqHN0Fc4p2ESt2HbbM7u7SsfWgPXMKGSScA=";
    };
    propagatedBuildInputs = [ fmt ];
    doCheck = !stdenv.hostPlatform.isWindows;
    meta = {
      description = "Generate C stubs from an OCaml description";
      homepage = "https://github.com/bobot/camlid";
      license = lib.licenses.lgpl21Only;
    };
  };

  camlzip = (osuper.camlzip.override { zlib = zlib-oc; }).overrideAttrs (o: {
    createFindlibDestdir = true;
    src = fetchFromGitHub {
      owner = "xavierleroy";
      repo = "camlzip";
      rev = "v1.14";
      hash = "sha256-vSLAbUKHX3m7UFKBOP3vOeuNNVQgmK3k75gWpGlsNEw=";
    };
  });

  camomile = osuper.camomile.overrideAttrs (o: {
    src = fetchFromGitHub {
      owner = "ocaml-community";
      repo = "Camomile";
      rev = "v2.1.0";
      hash = "sha256-jTWJSLNQwna1NgQ/X5bkHNtXsaEPcJPDuVHxUcVSdno=";
    };
    checkInputs = [ stdlib-random ];
    dontConfigure = true;
    doCheck = true;
  });

  bytesrw = osuper.bytesrw.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkg-config ];
  });

  cairo2 = osuper.cairo2.overrideAttrs (_: {
    postPatch = ''
      substituteInPlace ./src/dune --replace-fail "bigarray" ""
    '';
  });

  cairo2-gtk = buildDunePackage {
    pname = "cairo2-gtk";
    inherit (cairo2) version src;
    nativeBuildInputs = [
      nativeCairo
      pkg-config
    ];
    buildInputs = [
      dune-configurator
      gtk2.dev
    ];
    propagatedBuildInputs = [
      cairo2
      lablgtk
    ];
  };

  cf = callPackage ./cf { };
  cf-lwt = callPackage ./cf/lwt.nix { };

  charInfo_width = buildDunePackage {
    pname = "charInfo_width";
    version = "2.0.0";
    src = fetchFromGitHub {
      owner = "kandu";
      repo = "charInfo_width";
      rev = "2.0.0";
      hash = "sha256-JYAa3awHqW5lS4a+TSyK3+xQSi123PhfWwNUt5iOmjg=";
    };
    propagatedBuildInputs = [ camomile ];
    postPatch = ''
      substituteInPlace src/dune --replace-fail "result" ""
      substituteInPlace src/cfg.mli --replace-fail "Result.result" "result"
    '';
  };

  charrua = osuper.charrua.overrideAttrs (old: {
    version = "3.3.0";
    src = fetchurl {
      url = "https://github.com/mirage/charrua/releases/download/v3.3.0/charrua-3.3.0.tbz";
      hash = "sha256-nslDlmaJL8TMn7Cycc2/YIamfVX9FgW6AQ4+Y5+B5oA=";
    };
    propagatedBuildInputs = lib.remove cstruct old.propagatedBuildInputs;
  });

  charrua-server = osuper.charrua-server.overrideAttrs (old: {
    propagatedBuildInputs = lib.remove cstruct old.propagatedBuildInputs;
    checkInputs = [
      alcotest
      tcpip
    ];
  });

  charrua-client = buildDunePackage {
    pname = "charrua-client";
    inherit (charrua) version src;
    propagatedBuildInputs = [
      arp
      charrua
      cstruct
      duration
      ethernet
      fmt
      ipaddr
      logs
      lwt
      macaddr
      mirage-crypto-rng
      mirage-mtime
      mirage-net
      mirage-sleep
      randomconv
      tcpip
    ];
    doCheck = true;
    checkInputs = [
      alcotest
      charrua-server
    ];
    meta = charrua.meta // {
      description = "DHCP client library";
    };
  };

  charrua-unix = buildDunePackage {
    pname = "charrua-unix";
    inherit (charrua) version src;
    buildInputs = [
      charrua
      charrua-server
      cmdliner
      duration
      fmt
      ipaddr
      logs
      lwt
      lwt_log
      mtime
      rawlink-lwt
      tcpip
      tuntap
    ];
    meta = charrua.meta // {
      description = "Unix DHCP daemon";
      mainProgram = "charruad";
      platforms = lib.platforms.unix;
    };
  };

  # buildDunePackage checks the compiler version before overrideAttrs runs.
  charon = callPackage (path + "/pkgs/development/ocaml-modules/charon") {
    buildDunePackage =
      args:
      buildDunePackage (
        lib.extends (_: old: {
          minimalOCamlVersion = "4.14";
          buildInputs = [ ppxlib ];
          patches =
            (old.patches or [ ])
            ++ lib.optional (lib.versionOlder ocaml.version "5.1") ./charon-list-find-index.patch;
        }) args
      );
  };

  cmarkit = osuper.cmarkit.overrideAttrs (_: {
    buildPhase = "${topkg.buildPhase} --with-cmdliner true";
  });

  cudd = osuper.cudd.overrideAttrs (old: {
    version = "0.2";
    src = fetchurl {
      url = "https://github.com/gammalphi/cudd.ml/archive/refs/tags/0.2.tar.gz";
      hash = "sha256-gLaHwyyov2u4ItzXPMYFe7GwphPuYaC4T65TtobyJ5k=";
    };
    meta = old.meta // {
      homepage = "https://github.com/gammalphi/cudd.ml";
    };
  });

  cascade = osuper.cascade.overrideAttrs (
    old:
    {
      # The release archive embeds the CLI version in dune-project.
      version = "1.3.0";
      src = fetchurl {
        url = "https://github.com/samoht/cascade/releases/download/1.3.0/cascade-1.3.0.tbz";
        hash = "sha256-YkAQCxvGL34z+CD6PX8jFV82+cd9F6Sd6eNVkUFBSgg=";
      };
      checkInputs = old.checkInputs ++ [
        alcotest
        astring
        re
      ];
    }
    // lib.optionalAttrs (lib.versionAtLeast ocaml.version "5.6") {
      # OCaml 5.6 needs these shared types when consuming Cascade's public interfaces.
      postPatch = (old.postPatch or "") + ''
        substituteInPlace lib/dune \
          --replace-fail $'  values_intf\n' "" \
          --replace-fail $'  properties_intf\n' ""
        substituteInPlace test/cram/public_modules.t/run.t \
          --replace-fail $'  Properties\n' $'  Properties\n  Properties_intf\n' \
          --replace-fail $'  Values\n' $'  Values\n  Values_intf\n'
      '';
    }
  );

  caqti = osuper.caqti.overrideAttrs (_: {
    nativeCheckInputs = [ mdx ];
    checkInputs = [
      mdx
      alcotest
      re
    ];
    doCheck = true;
  });

  caqti-async = buildDunePackage {
    pname = "caqti-async";
    inherit (caqti) version src;

    postPatch = ''
      substituteInPlace caqti-async/lib/caqti_async.ml --replace-fail \
        "Ivar.fill_exn" "Ivar.fill"
    '';
    propagatedBuildInputs = [
      async_kernel
      async_unix
      caqti
      core_kernel
      conduit-async
    ];

    meta = caqti.meta // {
      description = "Async support for Caqti";
    };
  };

  carton = osuper.carton.overrideAttrs (_: {
    version = "1.4.0";
    src = fetchurl {
      url = "https://github.com/robur-coop/carton/releases/download/1.4.0/carton-1.4.0.tbz";
      hash = "sha256-Qx598OHCUgnlAr7CElIYkhziZSOQ2CxPvZc2VYFKwkc=";
    };
    minimalOCamlVersion = "4.12";
    patches = [ ];
    postPatch = "";
    buildInputs = [ ];
    propagatedBuildInputs = [
      cachet
      duff
      optint
      checkseum
      bstr
      decompress
      logs
      ohex
    ];
    checkInputs = [ ];
  });

  carton-lwt = osuper.carton-lwt.overrideAttrs (_: {
    propagatedBuildInputs = [
      carton
      lwt
      cachet-lwt
    ];
    nativeCheckInputs = [ ];
    checkInputs = [
      alcotest-lwt
      digestif
    ];
    doCheck = true;
  });

  carton-git = osuper.carton-git.override {
    carton = carton_0_7;
    carton-lwt = carton_lwt_0_7;
  };

  class_group_vdf = disableTests osuper.class_group_vdf;

  clz = buildDunePackage {
    pname = "clz";
    version = "0.1.0";
    src = builtins.fetchurl {
      url = "https://github.com/mseri/ocaml-clz/releases/download/0.1.0/clz-0.1.0.tbz";
      sha256 = "08n6qf5g470qx8xhvaizd061qcb3bndvb3c8b9p8cg98n3jpms4q";
    };
    propagatedBuildInputs = [
      ptime
      decompress
      bigstringaf
      lwt
      cohttp-lwt
    ];
  };

  curl = osuper.curl.override { curl = curl-oc; };

  curly = disableTests osuper.curly;

  sendmail = osuper.sendmail.overrideAttrs (old: {
    postPatch =
      (old.postPatch or "")
      + lib.optionalString (lib.versionOlder ocaml.version "5.2") ''
        substituteInPlace sendmail/sendmail_with_starttls.ml \
          --replace-fail 'Fun.compose' '(fun f g x -> f (g x))' \
          --replace-fail 'Seq.uncons seq' '(match seq () with Seq.Nil -> None | Seq.Cons (x, xs) -> Some (x, xs))'
      '';
  });

  sendmail-lwt = buildDunePackage {
    pname = "sendmail-lwt";
    inherit (colombe) version src;
    propagatedBuildInputs = [
      sendmail
      lwt
      tls-lwt
      ca-certs
    ];
  };

  re = osuper.re.overrideAttrs (_: {
    version = "1.14.0";
    src = fetchurl {
      url = "https://github.com/ocaml/ocaml-re/archive/refs/tags/1.14.0.tar.gz";
      hash = "sha256-4y60xvMZ/3QkHanhsAAy+ZAkE0cnG68620aPqqphYUc=";
    };
    minimalOCamlVersion = "4.13";
    doCheck = false;
  });

  received = buildDunePackage {
    pname = "received";
    version = "0.5.2";
    src = builtins.fetchurl {
      url = "https://github.com/mirage/colombe/releases/download/received-v0.5.2/colombe-received-v0.5.2.tbz";
      sha256 = "1gig5kpkp9rfgnvkrgm7n89vdrkjkbbzpd7xcf90dja8mkn7d606";
    };
    propagatedBuildInputs = [
      angstrom
      emile
      mrmime
      colombe
    ];
  };

  http =
    if lib.versionAtLeast ocaml.version "5.1" then
      osuper.http
    else
      buildDunePackage {
        pname = "http";
        version = "n/a";
        src = builtins.fetchurl {
          url = "https://github.com/mirage/ocaml-cohttp/releases/download/v6.0.0/cohttp-6.0.0.tbz";
          sha256 = "1a92xzqmw6isx56hw983spyiyrk61mjnk9h8wr52yd4b2apk9k2l";
        };
        doCheck = false;
      };

  cohttp = osuper.cohttp.overrideAttrs (
    o:
    {
      doCheck = false;
    }
    // lib.optionalAttrs (lib.versionOlder ocaml.version "5.1") {
      inherit (http) src version;
      propagatedBuildInputs = o.propagatedBuildInputs ++ [
        http
        logs
      ];
    }
  );
  cohttp_5_3 = cohttp;
  cohttp-async = osuper.cohttp-async.overrideAttrs (_: {
    postPatch =
      if lib.versionOlder "5.0" ocaml.version then
        ""
      else
        ''
          substituteInPlace "cohttp-async/src/client.ml" --replace-fail Ivar.fill_exn Ivar.fill
        '';
  });
  cohttp-async_5_3 = cohttp-async;
  cohttp-lwt_5_3 = cohttp-lwt;
  cohttp-server-lwt-unix = disableTests osuper.cohttp-server-lwt-unix;
  cohttp-lwt-jsoo = disableTests osuper.cohttp-lwt-jsoo;
  cohttp-top = disableTests osuper.cohttp-top;

  colombe = osuper.colombe.overrideAttrs (old: {
    version = "0.13.1";
    src = fetchurl {
      url = "https://github.com/mirage/colombe/releases/download/v0.13.1/colombe-0.13.1.tbz";
      hash = "sha256-3fWcyj4GNw1qgw9Ggp3lGPKfHPpgerT5+5bmI/CMyQY=";
    };
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ ocaml-syntax-shims ];
  });

  color = osuper.color.overrideAttrs (_: {
    version = "0.3.0";
    src = fetchurl {
      url = "https://github.com/anuragsoni/color/archive/refs/tags/0.3.0.tar.gz";
      hash = "sha256-H/pyTMFv4EqiU6hZHq4msiJ08UktZIiPb7jC9xZc7bw=";
    };
    doCheck = true;
    checkInputs = [ alcotest ];
  });

  conan = osuper.conan.overrideAttrs (_: {
    version = "0.0.8";
    src = fetchurl {
      url = "https://github.com/mirage/conan/releases/download/v0.0.8/conan-0.0.8.tbz";
      hash = "sha256-R4xt2sT7PD9D6ffHG+GqMJ0Y8JtH4Jf8mz5dzQR1N8U=";
    };
  });

  curses = osuper.curses.overrideAttrs (_: {
    version = "1.0.12";
    src = fetchurl {
      url = "https://github.com/mbacarella/curses/releases/download/1.0.12/curses-1.0.12.tbz";
      hash = "sha256-rOF2vo0AFKr37wm/+woDvwHu3OIT8DHGBqJq+4sbgi0=";
    };
    minimalOCamlVersion = "4.12";
  });

  dap = osuper.dap.overrideAttrs (old: {
    version = "1.1.0";
    src = fetchurl {
      url = "https://github.com/hackwaly/ocaml-dap/releases/download/1.1.0/dap-1.1.0.tbz";
      hash = "sha256-C0ze8uxhuY9ztoamy5zejd4UQECX9SqTZ8VfFmdEFxI=";
    };
    propagatedBuildInputs = old.propagatedBuildInputs ++ [ lwt_react ];
  });

  confero = callPackage ./confero { };

  console = osuper.console.overrideAttrs (old: {
    propagatedBuildInputs = old.propagatedBuildInputs ++ [
      cmdliner
      logs
    ];
  });

  cookie = callPackage ./cookie { };

  cppo = osuper.cppo.overrideAttrs (_: {
    src = fetchFromGitHub {
      owner = "ocaml-community";
      repo = "cppo";
      rev = "fe1e27112d34fd9a7f68f268508663d436d41ac6";
      hash = "sha256-BMYjsAKshiRGPHERF0/kP0heb8ZHlq5eCpMDQQJ+F4U=";
    };
  });

  crowbar = osuper.crowbar.overrideAttrs (o: {
    doCheck = lib.versionAtLeast ocaml.version "5.0";
  });

  cryptokit = (osuper.cryptokit.override { zlib = zlib-oc; });

  csexp = osuper.csexp.overrideAttrs (_: {
    version = "1.6.0";
    src = fetchurl {
      url = "https://github.com/ocaml-dune/csexp/releases/download/1.6.0/csexp-1.6.0.tbz";
      hash = "sha256-g82F86+dN9LaaCBc9erTTzR85FGMxQcFkT+oRLJFAqU=";
    };
    minimalOCamlVersion = "4.11";
  });

  ctypes = osuper.ctypes.overrideAttrs (o: {
    nativeBuildInputs = o.nativeBuildInputs ++ [ pkg-config ];
  });

  ctypes-foreign = osuper.ctypes-foreign.override { libffi = libffi-oc.dev; };

  data-encoding = osuper.data-encoding.overrideAttrs (o: {
    buildInputs = [ ];
    propagatedBuildInputs = o.propagatedBuildInputs ++ [ ppx_expect ];
  });

  dataloader = callPackage ./dataloader { };
  dataloader-lwt = callPackage ./dataloader/lwt.nix { };

  decimal = callPackage ./decimal { };

  dolmen = osuper.dolmen.overrideAttrs (old: {
    version = "0.11";
    src = fetchurl {
      url = "https://github.com/Gbury/dolmen/releases/download/v0.11/dolmen-0.11.tbz";
      hash = "sha256-I1x4ofTavGwRbT0c9Rryhss/vtcTxhFs1dGxy+0MyH8=";
    };
    propagatedBuildInputs = old.propagatedBuildInputs ++ [
      dune-site
      uutf
    ];
  });

  dolmen_loop = osuper.dolmen_loop.overrideAttrs (old: {
    propagatedBuildInputs = old.propagatedBuildInputs ++ [ zarith ];
  });

  dolmen_lsp = osuper.dolmen_lsp.overrideAttrs (_: {
    patches = [ ];
  });

  # smtml has not yet adopted the Dolmen 0.11 API.
  smtml =
    let
      oldDolmen = oself.overrideScope (_: _: { dolmen = osuper.dolmen; });
    in
    (osuper.smtml.override { inherit (oldDolmen) dolmen_model dolmen_type; }).overrideAttrs (old: {
      version = "0.32.0";
      src = fetchurl {
        url = "https://github.com/formalsec/smtml/archive/refs/tags/v0.32.0.tar.gz";
        hash = "sha256-whwKVx7GgSZ89YL6WeEcgSus3DQj6rdwY1JtKvpyUTo=";
      };
      buildInputs = old.buildInputs ++ [ ppx_deriving ];
      propagatedBuildInputs = old.propagatedBuildInputs ++ [
        farith
        fmt
        logs
      ];
      checkInputs = [
        mdx
        alcotest
      ];
    });

  domain-local-await = disableTests osuper.domain-local-await;
  thread-table = disableTests osuper.thread-table;

  dns-certify = osuper.dns-certify.overrideAttrs (old: {
    # X.509 1.3 folds path building into verify_chain_of_trust (ocaml-dns#444).
    patches = (old.patches or [ ]) ++ [
      (fetchurl {
        url = "https://github.com/mirage/ocaml-dns/commit/a3f09c23c61260512f18f2bc5f45fb96b67c622d.patch";
        hash = "sha256-QruXhK8lRGVqGxCQ12BC16fjFTXIdusGMYhtHdGhKsc=";
      })
    ];
  });

  domainslib = disableTests osuper.domainslib;

  rfc1951 = buildDunePackage {
    pname = "rfc1951";
    inherit (decompress) src version;
    propagatedBuildInputs = [ decompress ];
  };

  digestif = osuper.digestif.overrideAttrs (_: {
    postPatch = ''
      rm -rf fuzz
    '';
  });

  dkim = buildDunePackage {
    pname = "dkim";
    version = "0.7.0";
    src = builtins.fetchurl {
      url = "https://github.com/mirage/ocaml-dkim/releases/download/v0.7.0/dkim-0.7.0.tbz";
      sha256 = "1aa3s83w7kwgzq8r0r7d32psq36cxn498yml002qi076rimkqp6x";
    };
    propagatedBuildInputs = [
      astring
      hmap
      logs
      mirage-crypto-pk
      domain-name
      x509
      mrmime
    ];
  };
  dkim-bin = buildDunePackage {
    pname = "dkim-bin";
    inherit (dkim) src version;
    propagatedBuildInputs = [
      dkim
      lwt
      tls
      ca-certs
      cmdliner
      logs
      fmt
      fpath
      dns-client
      dns-client-lwt
    ];
  };
  dkim-mirage = buildDunePackage {
    pname = "dkim-mirage";
    inherit (dkim) src version;
    propagatedBuildInputs = [
      dkim
      lwt
      mirage-time
      mirage-clock
      tcpip
      dns-client-mirage
    ];
  };

  dream-html = callPackage ./dream-html { };
  dream =
    let
      mf = multipart_form.override { upstream = true; };
    in
    osuper.dream.override {
      multipart_form-lwt = multipart_form-lwt.override { multipart_form = mf; };
    };

  dream-livereload = callPackage ./dream-livereload { };

  dream-mirage = buildDunePackage {
    pname = "dream-mirage";
    inherit (dream) version src;
    minimalOCamlVersion = "4.13";
    buildInputs = [ lwt_ppx ];
    propagatedBuildInputs = [
      bigarray-compat
      bigstringaf
      digestif
      dream
      dream-httpaf
      dream-pure
      duration
      h2
      lwt
      mimic
      mirage-time
      paf
      rresult
      tcpip
      tls-mirage
    ];
    meta = dream.meta // {
      description = "Dream web framework for MirageOS";
    };
  };

  dream-serve = callPackage ./dream-serve { };

  multicore-magic-dscheck =
    if lib.versionAtLeast ocaml.version "5.2" then osuper.multicore-magic-dscheck else null;

  dune = oself.dune_3;
  dune_2 = oself.dune_3;
  dune_3 =
    let
      version = "3.26.0";
      dune_pkg = oself.callPackage (path + "/pkgs/by-name/du/dune/package.nix") {
        inherit version;
        buildPackages = buildPackages // {
          buildPackages = {
            ocamlPackages = oself;
          };
        };
      };
    in
    dune_pkg.overrideAttrs (o: {
      # Nixpkgs requests an older Dune source for some OCaml 4.12 libraries.
      src =
        if o.version == version then
          fetchurl {
            url = "https://github.com/ocaml/dune/releases/download/${version}/dune-${version}.tbz";
            hash = "sha256-+ELb2d9TePS5Ad5O6Yk6HSk+rDLwbRxnT5CAjvmQzWk=";
          }
        else
          o.src;
      nativeBuildInputs = o.nativeBuildInputs ++ [ makeWrapper ];
      postFixup =
        if stdenv.hostPlatform.isDarwin then
          ''
            wrapProgram $out/bin/dune \
            --suffix PATH : "${darwin.sigtool}/bin"
          ''
        else
          "";
    });

  dune-action-trace = buildDunePackage {
    pname = "dune-action-trace";
    inherit (dune_3) src version;
    propagatedBuildInputs = [ csexp ];
  };
  dune-build-info = osuper.dune-build-info.overrideAttrs (o: {
    inherit (dune_3) src version;
    buildInputs = [ ];
    meta = o.meta // {
      inherit (dune_3.meta) homepage;
    };
  });
  dune-monitor = buildDunePackage {
    pname = "dune-monitor";
    inherit (dune_3) src version;
    minimalOCamlVersion = "4.14";
    buildInputs = [
      csexp
      dune-build-info
      dune-rpc
      dune-rpc-lwt
      lwd
      lwt
      nottui
      notty-community
      pp
      stdune
      xdg
    ];
    meta = {
      inherit (dune_3.meta) homepage license changelog;
      description = "Interactive terminal monitor for Dune builds";
      mainProgram = "dune-monitor";
      platforms = lib.platforms.unix;
    };
  };
  dune-rpc = osuper.dune-rpc.overrideAttrs (o: {
    propagatedBuildInputs = o.propagatedBuildInputs ++ [ re ];
  });
  dune-rpc-lwt = callPackage ./dune/rpc-lwt.nix { };
  dune-rules-plugin = buildDunePackage {
    pname = "dune-rules-plugin";
    inherit (dune_3) src version;
    minimalOCamlVersion = "5.4";
    propagatedBuildInputs = [
      csexp
      dune-rpc
    ];
    meta = {
      inherit (dune_3.meta) homepage license changelog;
      description = "API for writing Dune rule plugins";
    };
  };
  dune-rules-plugin-lwt = buildDunePackage {
    pname = "dune-rules-plugin-lwt";
    inherit (dune_3) src version;
    minimalOCamlVersion = "5.4";
    propagatedBuildInputs = [
      dune-rpc-lwt
      dune-rules-plugin
      lwt
    ];
    meta = {
      inherit (dune_3.meta) homepage license changelog;
      description = "API for writing Dune rule plugins using Lwt";
    };
  };
  # These packages have been merged into dune-rpc.
  dune-action-plugin = null;
  dune-glob = null;
  dune-private-libs = osuper.dune-private-libs.overrideAttrs (_: {
    # The META parser and section library are self-contained as of Dune 3.26.
    propagatedBuildInputs = [ ];
  });
  fiber = osuper.fiber.overrideAttrs (o: {
    propagatedBuildInputs = [
      dyn
      stdune
    ];
  });
  fiber-lwt = buildDunePackage {
    pname = "fiber-lwt";
    inherit (fiber) version src;
    propagatedBuildInputs = [
      pp
      fiber
      lwt
      stdune
    ];
  };

  farith = osuper.farith.overrideAttrs (o: {
    propagatedBuildInputs = o.propagatedBuildInputs ++ [ base ];
    # The release ships the extracted OCaml sources. Regenerating them would
    # pull Rocq's own OCaml toolchain into the build.
    postPatch = ''
      substituteInPlace dune-project --replace-fail "(using coq 0.3)" ""
      echo '(data_only_dirs thry extract extracted)' >> dune
    '';
  });

  pp = osuper.pp.overrideAttrs (_: {
    doCheck = !(lib.versionOlder "5.3" ocaml.version);
  });

  windtrap = osuper.windtrap.overrideAttrs (_: {
    # The domain tests use Gc.Memprof.discard, available from OCaml 5.3.
    doCheck = lib.versionAtLeast ocaml.version "5.3";
  });

  aeneas = osuper.aeneas.overrideAttrs (o: {
    propagatedBuildInputs = o.propagatedBuildInputs ++ [ result ];
    postPatch = ''
      substituteInPlace dune --replace-fail "charon" " charon result"
    '';
  });

  dune-release =
    let
      runtimeInputs = [
        opam
        findlib
        nativeGit
        mercurial
        bzip2
        gnutar
        coreutils
      ];
    in
    osuper.dune-release.overrideAttrs (o: {
      nativeBuildInputs = [
        makeWrapper
        ocaml
        dune
      ]
      ++ runtimeInputs;
      buildInputs = o.buildInputs ++ [ result ];
      checkInputs = [ alcotest ] ++ runtimeInputs;
      postPatch = ''
        substituteInPlace lib/dune --replace-fail "curly" " curly result "
      '';
      preFixup = ''
        wrapProgram $out/bin/dune-release \
          --prefix PATH : "${lib.makeBinPath runtimeInputs}"
      '';
    });

  eigen = osuper.eigen.overrideAttrs (_: {
    src = builtins.fetchurl {
      url = "https://github.com/owlbarn/eigen/releases/download/0.3.3/eigen-0.3.3.tbz";
      sha256 = "1kiy0pg0a5cnf9zff0137lfgbk7nbs5yc9dimwqdr5lihbi88cd9";
    };
    buildInputs = [ dune-configurator ];
    meta.platforms = lib.platforms.all;
    postPatch = ''
      substituteInPlace "eigen/configure/configure.ml" --replace-fail '-mcpu=apple-m1' ""
      substituteInPlace "eigen_cpp/configure/configure.ml" --replace-fail '-mcpu=apple-m1' ""
    '';
  });

  eio-ssl =
    if lib.versionAtLeast ocaml.version "5.2" then
      callPackage ./eio-ssl { }
    else if lib.versionAtLeast ocaml.version "5.0" then
      osuper.eio-ssl
    else
      null;

  ecs = buildDunePackage {
    pname = "ecs";
    version = "0.1.0";
    src = fetchurl {
      url = "https://github.com/dalps/ocaml-ecs/archive/refs/tags/0.1.0.tar.gz";
      hash = "sha256-Z2VZ/T+hRoXosiFwLJzIXNWYEGzqj36eAIXh+yf2Buw=";
    };
    minimalOCamlVersion = "4.14";
    propagatedBuildInputs = [ ppxlib ];
    doCheck = true;
    checkInputs = [ ppx_expect ];
    meta = {
      description = "Entity component system with a PPX for deriving component types";
      homepage = "https://codeberg.org/dalps/ocaml-ecs";
      license = lib.licenses.mit;
    };
  };

  elpi = osuper.elpi.overrideAttrs (old: {
    version = "4.1.4";
    src = fetchurl {
      url = "https://github.com/LPCIC/elpi/releases/download/v4.1.4/elpi-4.1.4.tbz";
      hash = "sha256-yQg7mOXSLNP0Z1R7J8tPfhrHozisYobryiuytbB3K/8=";
    };
    minimalOCamlVersion = "4.13";
    nativeBuildInputs = old.nativeBuildInputs ++ [ atdts ];
  });

  ppx_elpi = buildDunePackage {
    pname = "ppx_elpi";
    inherit (elpi) version src;
    minimalOCamlVersion = "4.13";
    propagatedBuildInputs = [
      elpi
      ppxlib
      re
    ];
    doCheck = lib.versionAtLeast ppx_deriving.version "6.2";
    checkInputs = [ ppx_deriving ];
    checkPhase = ''
      runHook preCheck
      dune build --only-packages ppx_elpi --profile release -j "$NIX_BUILD_CORES" @runtest-ppx
      runHook postCheck
    '';
    meta = elpi.meta // {
      description = "PPX extension for embedding Elpi in OCaml";
    };
  };

  elpi-json = buildDunePackage {
    pname = "elpi-json";
    inherit (elpi) version src;
    minimalOCamlVersion = "4.14";
    buildInputs = [
      ppx_deriving
      ppx_elpi
    ];
    propagatedBuildInputs = [
      elpi
      yojson
    ];
    # Keep the findlib paths for the dependencies of the dynamically loaded plugin.
    postPatch = ''
      substituteInPlace elpi-json/test/dune \
        --replace-fail 'OCAMLPATH %{workspace_root}/../install/default/lib' \
          'OCAMLPATH %{workspace_root}/../install/default/lib:%{env:OCAMLPATH=}'
    '';
    doCheck = true;
    checkPhase = ''
      runHook preCheck
      dune runtest -p elpi-json -j "$NIX_BUILD_CORES" elpi-json
      runHook postCheck
    '';
    meta = elpi.meta // {
      description = "Yojson bindings for Elpi";
    };
  };

  elpi-lsp =
    if lib.versionAtLeast lsp.version "1.20" && lib.versionOlder lsp.version "1.29" then
      buildDunePackage {
        pname = "elpi-lsp";
        inherit (elpi) version src;
        minimalOCamlVersion = "4.14";
        buildInputs = [
          elpi
          sel
          lsp
          ppx_optcomp
          jsonrpc
          yojson
        ];
        meta = elpi.meta // {
          description = "Language server for Elpi";
          mainProgram = "elpi-lsp";
        };
      }
    else
      null;

  eris = osuper.eris.overrideAttrs (o: {
    postPatch = (o.postPatch or "") + ''
      substituteInPlace lib/crypto/zig/dune \
        --replace-fail '(external_library_name liberis_crypto)' \
        '(external_library_name liberis_crypto) (deps eris_crypto.h)'
    '';
  });

  extlib-1-7-9 = osuper.extlib-1-7-9.overrideAttrs (_: {
    src = fetchFromGitHub {
      owner = "ygrek";
      repo = "ocaml-extlib";
      rev = "99333426030c6d5a1d782a4193dbb9230e8455ee";
      hash = "sha256-5DcvGuCtGjMILGozlYRvpUSNh6+P6r/j4R8aVUtVlFU=";
    };
  });

  ez_opam_file = osuper.ez_opam_file.overrideAttrs (o: {
    postPatch = (o.postPatch or "") + ''
      substituteInPlace test/output-tests/dune \
        --replace-fail '(run cat test1.expected)' \
        '(run cat %{dep:test1.expected})'
    '';
  });

  extunix = osuper.extunix.overrideAttrs (o: {
    src =
      if lib.versionOlder "5.3" ocaml.version then
        o.src
      else
        builtins.fetchurl {
          url = "https://github.com/ygrek/extunix/releases/download/v0.4.3/extunix-0.4.3.tbz";
          sha256 = "1i79wal5nddkfdyaj5bl05v8ypp4w9lvjsay552x0sxqjn2n6q0l";
        };
  });

  facile = buildDunePackage rec {
    pname = "facile";
    version = "1.1.4";

    src = builtins.fetchurl {
      url = "https://github.com/Emmanuel-PLF/facile/releases/download/${version}/facile-${version}.tbz";
      sha256 = "0jqrwmn6fr2vj2rrbllwxq4cmxykv7zh0y4vnngx29f5084a04jp";
    };

    doCheck = true;
    postPatch = "echo '(lang dune 2.0)' > dune-project";
    meta = {
      homepage = "http://opti.recherche.enac.fr/facile/";
      license = lib.licenses.lgpl21Plus;
      description = "A Functional Constraint Library";
    };
  };

  ff-pbt = osuper.ff-pbt.overrideAttrs (o: {
    propagatedBuildInputs = o.propagatedBuildInputs ++ [ alcotest ];
  });

  flow_parser = callPackage ./flow_parser { };

  fsevents = callPackage ./fsevents { };
  fsevents-lwt = callPackage ./fsevents/lwt.nix { };

  functory = stdenv.mkDerivation {
    pname = "ocaml${ocaml.version}-functory";
    version = "0.6";
    src = builtins.fetchurl {
      url = "https://github.com/backtracking/functory/releases/download/v-0-6/functory-0.6.tar.gz";
      sha256 = "18wpyxblz9jh5bfp0hpffnd0q8cq1b0dqp0f36vhqydfknlnpx8y";
    };

    nativeBuildInputs = [
      ocaml
      findlib
    ];
    strictDeps = true;
    installTargets = [ "ocamlfind-install" ];
    createFindlibDestdir = true;
    postPatch = ''
      substituteInPlace network.ml --replace-fail "Pervasives." "Stdlib."
    '';

    meta = with lib; {
      homepage = "https://www.lri.fr/~filliatr/functory/";
      description = "A distributed computing library for Objective Caml which facilitates distributed execution of parallelizable computations in a seamless fashion";
      license = licenses.lgpl21;
      inherit (ocaml.meta) platforms;
    };
  };

  gitlab-unix = disableTests osuper.gitlab-unix;

  gluten = callPackage ./gluten { };
  gluten-lwt = callPackage ./gluten/lwt.nix { };
  gluten-lwt-unix = callPackage ./gluten/lwt-unix.nix { };
  gluten-mirage = callPackage ./gluten/mirage.nix { };
  gluten-async = callPackage ./gluten/async.nix { };
  gluten-eio =
    if lib.versionAtLeast ocaml.version "5.0" then callPackage ./gluten/eio.nix { } else null;

  google-drive-ocamlfuse = osuper.google-drive-ocamlfuse.overrideAttrs (old: {
    version = "0.9.3";
    src = fetchurl {
      url = "https://github.com/astrada/google-drive-ocamlfuse/archive/refs/tags/v0.9.3.tar.gz";
      hash = "sha256-X335jKQlrfksZc8wrZjA/w1LRUlAEu/l2FT9kkDyZXw=";
    };
    buildInputs = old.buildInputs ++ [
      camlidl
      cryptokit
    ];
  });

  grenier = osuper.grenier.overrideAttrs (_: {
    postPatch = ''
      substituteInPlace balmap/set.ml \
        --replace-fail \
          '  let is_singleton = function Node (_, Leaf, _, Leaf) -> true | Leaf | Node _ -> false' \
          $'  let is_singleton = function Node (_, Leaf, _, Leaf) -> true | Leaf | Node _ -> false\n\n  let singleton_to_elt = function\n    | Node (_, Leaf, elt, Leaf) -> Some elt\n    | Leaf | Node _ -> None'
      substituteInPlace balmap/map.ml \
        --replace-fail \
          '  let is_singleton = function Node (_, Leaf, _, _, Leaf) -> true | Leaf | Node _ -> false' \
          $'  let is_singleton = function Node (_, Leaf, _, _, Leaf) -> true | Leaf | Node _ -> false\n\n  let singleton_to_binding = function\n    | Node (_, Leaf, key, value, Leaf) -> Some (key, value)\n    | Leaf | Node _ -> None'
    '';
  });

  gen_js_api = osuper.gen_js_api.overrideAttrs (
    _:
    lib.optionalAttrs (lib.versionAtLeast ppxlib.version "0.37") {
      version = "1.1.7";
      src = fetchurl {
        url = "https://github.com/LexiFi/gen_js_api/archive/refs/tags/v1.1.7.tar.gz";
        hash = "sha256-B4lEJYejR3xXKMf3SVL6Z/2CJ+40QM2qqi9IKeXxxeM=";
      };
      minimalOCamlVersion = "4.13";
      doCheck = true;
    }
  );

  git = osuper.git.override {
    carton = carton_0_7;
    carton-lwt = carton_lwt_0_7;
  };

  goblint-cil = osuper.goblint-cil.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ ppxlib ];
  });

  gendarme = osuper.gendarme.overrideAttrs (old: {
    version = "1.0.0";
    src = fetchurl {
      url = "https://github.com/bensmrs/gendarme/archive/refs/tags/1.0.tar.gz";
      hash = "sha256-BFd7nt+oozNp8TweWeRey6zhtK+UmZzmNrsUrm1M0l0=";
    };
    meta = old.meta // {
      changelog = "https://github.com/bensmrs/gendarme/releases/tag/1.0";
    };
  });

  gendarme-sexp = buildDunePackage {
    pname = "gendarme-sexp";
    inherit (gendarme) version src;
    minimalOCamlVersion = "4.13";
    propagatedBuildInputs = [
      ppx_marshal_ext
      sexplib
    ];
    meta = gendarme.meta // {
      description = "Marshal OCaml data structures to S-expressions";
    };
  };

  ppx_marshal = osuper.ppx_marshal.overrideAttrs (old: {
    checkInputs = old.checkInputs ++ [ gendarme-sexp ];
  });

  graphql_parser = callPackage ./graphql/parser.nix { };
  graphql = callPackage ./graphql { };
  graphql-lwt = callPackage ./graphql/lwt.nix { };
  graphql-async = callPackage ./graphql/async.nix { };

  graphql-cohttp = osuper.graphql-cohttp.overrideAttrs (o: {
    postPatch = ''
      substituteInPlace "graphql-cohttp/src/graphql_websocket.ml" \
        --replace-fail "~flush:true" ""
    '';
  });

  hacl-star = osuper.hacl-star.overrideAttrs (_: {
    postPatch = ''
      substituteInPlace ./dune --replace-fail "libraries " "libraries ctypes.stubs "
    '';
  });

  hack_parallel = osuper.hack_parallel.override { sqlite = sqlite-oc; };

  h2 = callPackage ./h2 { };
  h2-lwt = callPackage ./h2/lwt.nix { };
  h2-lwt-unix = callPackage ./h2/lwt-unix.nix { };
  h2-mirage = callPackage ./h2/mirage.nix { };
  h2-async = callPackage ./h2/async.nix { };
  h2-eio = if lib.versionAtLeast ocaml.version "5.0" then callPackage ./h2/eio.nix { } else null;

  hpack = callPackage ./h2/hpack.nix { };

  hachis = buildDunePackage {
    pname = "hachis";
    version = "20240918";
    src = fetchFromGitHub {
      owner = "fpottier";
      repo = "hachis";
      rev = "20240918";
      hash = "sha256-zrsrzZPBqnzEyk+BQqxSSf3j0+h+YfHC/1T0BY1xNcE=";
    };
    nativeBuildInputs = [ cppo ];
  };

  hdr_histogram = buildDunePackage {
    pname = "hdr_histogram";
    version = "0.0.6";
    src = fetchurl {
      url = "https://github.com/ocaml-multicore/hdr_histogram_ocaml/releases/download/0.0.6/hdr_histogram-0.0.6.tbz";
      hash = "sha256-hv1a3b4Tu1tInuu8mQiiIJr59t1RhzdQfBXcHhraBU4=";
    };
    # Dune 3.25 sandboxes ctypes generation and needs the generated header declared.
    postPatch = ''
      substituteInPlace lib/dune \
        --replace-fail '(external_library_name hdr_histogram)' \
          '(external_library_name hdr_histogram) (deps hdr_histogram.h)'
    '';
    dontUseCmakeConfigure = true;
    nativeBuildInputs = [
      cmake
      pkg-config
    ];
    propagatedBuildInputs = [
      zlib-oc
      ctypes
      ctypes-foreign
    ];
  };

  hilite = buildDunePackage {
    pname = "hilite";
    version = "0.6.0";
    src = fetchurl {
      url = "https://patrick.sirref.org/software/hilite/releases/hilite-0.6.0.tbz";
      hash = "sha256-FHDzqycNbwWacB54o2orxiCYVD9TSaJoxkJvZaAPYjw=";
    };

    # The release archive still has the development version in dune-project.
    postPatch = ''
      substituteInPlace dune-project \
        --replace-fail '(version v0.5.0-30-gf279dda)' '(version 0.6.0)'
    '';

    propagatedBuildInputs = [
      cmarkit
      re
      textmate-language
    ];
    doCheck = true;
    nativeCheckInputs = [ mdx ];
    checkInputs = [ mdx ];
  };

  httpun-types = callPackage ./httpun/types.nix { };
  httpun = callPackage ./httpun { };
  httpun-lwt = callPackage ./httpun/lwt.nix { };
  httpun-lwt-unix = callPackage ./httpun/lwt-unix.nix { };
  httpun-mirage = callPackage ./httpun/mirage.nix { };
  httpun-async = callPackage ./httpun/async.nix { };
  httpun-eio =
    if lib.versionAtLeast ocaml.version "5.0" then callPackage ./httpun/eio.nix { } else null;

  flint = osuper.flint.overrideAttrs (old: {
    version = "0.5.0";
    src = fetchurl {
      url = "https://github.com/bobot/ocaml-flint/releases/download/0.5.0/flint-0.5.0.tbz";
      hash = "sha256-ccP2rhsdI/FAsKVQnHmJ4z2m9N70X2T21x7LQbgdtzE=";
    };
    minimalOCamlVersion = "4.14";
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkg-config ];
    buildInputs = (old.buildInputs or [ ]) ++ [ camlid ];
  });

  hxd = disableTests osuper.hxd;

  hyper = callPackage ./hyper { };

  index = osuper.index.overrideAttrs (
    old:
    {
      # Dune 3.26 rejects the CLI test's directory as a file target (mirage/index#408).
      patches = lib.optionals (lib.versionOlder ocaml.version "5.0") old.patches ++ [
        (fetchpatch {
          url = "https://github.com/mirage/index/commit/238b29d71b17dfde2396061d13c689853951be16.patch";
          hash = "sha256-6kdM0w11zo+P/c2981LCE25ABaRxy4ZoMi9MUSrEdPA=";
        })
      ];
      postPatch = ''
        substituteInPlace test/unix/dune --replace-fail "logs.fmt" "logs.fmt logs.threaded"
      '';
    }
    // lib.optionalAttrs (lib.versionAtLeast ocaml.version "5.0") {
      version = "1.7.0";
      src = fetchurl {
        url = "https://github.com/mirage/index/releases/download/1.7.0/index-1.7.0.tbz";
        hash = "sha256-eHSmtoiIyjrxzCUiYqG7rUY4i3js+p4gEJ2HTSjALLI=";
      };
      postPatch = "";
      minimalOCamlVersion = "5.0";
      propagatedBuildInputs = old.propagatedBuildInputs ++ [ jsonm ];
    }
  );

  inotify-eio = callPackage ./inotify/eio.nix { };

  iomux = osuper.iomux.overrideAttrs (_: {
    hardeningDisable = [ "strictoverflow" ];
  });

  ipaddr = disableTests osuper.ipaddr;

  macaddr = disableTests osuper.macaddr;

  ipaddr-sexp = osuper.ipaddr-sexp.overrideAttrs (o: {
    propagatedBuildInputs = o.propagatedBuildInputs ++ [ ppx_sexp_conv ];
  });

  irmin-graphql = disableTests osuper.irmin-graphql;
  irmin-server = buildDunePackage {
    pname = "irmin-server";
    inherit (irmin) src version;
    propagatedBuildInputs = [
      optint
      irmin
      ppx_irmin
      irmin-pack
      uri
      fmt
      cmdliner
      logs
      lwt
      conduit-lwt-unix
      websocket-lwt-unix
      cohttp-lwt-unix
      ppx_blob
      digestif
    ];
    checkInputs = [ alcotest-lwt ];
    doCheck = true;
  };
  irmin-pack-tools = buildDunePackage {
    pname = "irmin-pack-tools";
    inherit (irmin) src version;
    propagatedBuildInputs = [
      ppx_repr
      cmdliner
      ppx_irmin
      ptime
      irmin-pack
      hex
      notty-community
      irmin-tezos
    ];
    postPatch = ''
      substituteInPlace "src/irmin-pack-tools/tezos_explorer/dune" \
        --replace-fail notty notty-community
    '';
  };
  irmin-watcher =
    if lib.versionAtLeast ocaml.version "5.2" then
      callPackage ./irmin-watcher { }
    else
      osuper.irmin-watcher;

  # Irmin still uses the Lwt API removed in irmin-watcher 0.6.
  irmin-fs = osuper.irmin-fs.override { irmin-watcher = osuper.irmin-watcher; };
  irmin-git = disableTests (osuper.irmin-git.override { irmin-watcher = osuper.irmin-watcher; });
  irmin-tezos = osuper.irmin-tezos.overrideAttrs (old: {
    # Alcotest 1.10 no longer creates _build in the test's working directory.
    postPatch = (old.postPatch or "") + ''
      substituteInPlace test/irmin-pack/dune \
        --replace-fail '(run ./test.exe -q --color=always)' \
          '(progn (run mkdir -p _build) (run ./test.exe -q --color=always))'
    '';
  });
  ppx_irmin = osuper.ppx_irmin.overrideAttrs (_: {
    src = fetchFromGitHub {
      owner = "mirage";
      repo = "irmin";
      rev = "7a09a06fff67bc4981faca36a332c51fc16e819e";
      hash = "sha256-bnmecOgf6wBjgxtlaDc4K5JF30tZNlIo5QkUFZG1ROY=";
    };
  });

  iostream = buildDunePackage {
    pname = "iostream";
    version = "0.1";
    src = builtins.fetchurl {
      url = "https://github.com/c-cube/ocaml-iostream/releases/download/v0.2.2/iostream-0.2.2.tbz";
      sha256 = "17c2wg6cyhi030vw922p3h6z525h5x2amz2lij6gx96c1zr2a9vd";
    };
  };

  iso639 = buildDunePackage {
    pname = "iso639";
    version = "0.0.5";
    src = builtins.fetchurl {
      url = "https://github.com/paurkedal/ocaml-iso639/releases/download/v0.0.5/iso639-v0.0.5.tbz";
      sha256 = "11bk38m5wsh3g4pr1px3865w8p42n0cq401pnrgpgyl25zdfamk0";
    };
  };

  itv-tree = buildDunePackage {
    pname = "itv-tree";
    version = "2.2";
    src = fetchFromGitHub {
      owner = "UnixJunkie";
      repo = "interval-tree";
      rev = "v2.2";
      sha256 = "sha256-jt8JnY5l9uW5Epjv1ZqGDiLEFU4HHsebcCIS7n6gh6M=";
    };

    propagatedBuildInputs = [ camlp-streams ];
  };

  iter = osuper.iter.overrideAttrs (o: {
    # https://github.com/c-cube/iter/pull/46
    postPatch = (o.postPatch or "") + ''
      substituteInPlace dune \
        --replace-fail '(:dep README.md)' '(package iter) (:dep README.md)'
    '';
  });

  jingoo = osuper.jingoo.overrideAttrs (o: {
    propagatedBuildInputs = o.propagatedBuildInputs ++ [ ppxlib ];
  });

  jose = osuper.jose.overrideAttrs (old: {
    propagatedBuildInputs = old.propagatedBuildInputs ++ [
      digestif
      eqaf
      mirage-crypto
      mirage-crypto-pk
      mirage-crypto-ec
      ptime
    ];
  });

  js_of_ocaml-toplevel = osuper.js_of_ocaml-toplevel.overrideAttrs (old: {
    propagatedBuildInputs = (old.propagatedBuildInputs or [ ]) ++ [ js_of_ocaml ];
  });

  junit_alcotest = osuper.junit_alcotest.overrideAttrs (old: {
    # Alcotest 1.10 no longer embeds inferred locations in exception text.
    postPatch = (old.postPatch or "") + ''
      substituteInPlace alcotest/test/alcotest_report.expected \
        --replace-fail $'&#27;[1mFile &quot;alcotest/junit_alcotest.ml&quot;, line 22, character 6:\n&#27;[0m' ""
    '';
  });

  mariadb = osuper.mariadb.overrideAttrs (old: {
    minimalOCamlVersion = "4.11";
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkg-config ];
  });

  jsonrpc = osuper.jsonrpc.overrideAttrs (o: {
    version =
      if lib.versionAtLeast ocaml.version "5.5" && lib.versionOlder ocaml.version "5.6" then
        "1.28.1"
      else if lib.versionAtLeast ocaml.version "5.4" && lib.versionOlder ocaml.version "5.5" then
        "1.26.1"
      else
        o.version;
    src =
      if lib.versionOlder "5.6" ocaml.version then
        builtins.fetchurl {
          url = "https://github.com/ocaml/ocaml-lsp/releases/download/1.28.0-506_preview/lsp-1.28.0-506.preview.tbz";
          sha256 = "0f82rnhx4ig7n1vsyrvpjjn2mq271nnzq2v07cdnbq4q35qh63wf";
        }
      else if lib.versionOlder "5.5" ocaml.version then
        builtins.fetchurl {
          url = "https://github.com/ocaml/ocaml-lsp/releases/download/1.28.1/lsp-1.28.1.tbz";
          sha256 = "sha256-ErUjebk01plnO9gmuhbiBodVWu3O/FWjnGivu2IPuhk=";
        }
      else if lib.versionOlder "5.4" ocaml.version then
        builtins.fetchurl {
          url = "https://github.com/ocaml/ocaml-lsp/releases/download/1.26.1/lsp-1.26.1.tbz";
          sha256 = "sha256-EPZ5JIly5WWKrUYp7WqlD4GUI1aRiqlDAchDn/4ZoN0=";
        }
      else if lib.versionOlder "5.3" ocaml.version then
        builtins.fetchurl {
          url = "https://github.com/ocaml/ocaml-lsp/releases/download/1.23.1/lsp-1.23.1.tbz";
          sha256 = "0wbmdp2rf61arc6phkzlvdc9k3pajgg5ks378hhflfb60aaf6iy7";
        }
      else if lib.versionOlder "5.2" ocaml.version then
        builtins.fetchurl {
          url = "https://github.com/ocaml/ocaml-lsp/releases/download/1.21.0/lsp-1.21.0.tbz";
          sha256 = "05zprrbhpv80qlnlvnipx9vlkq7xm1cgnjvp8fxd5l13zwvh71v7";
        }
      else if lib.versionOlder "4.14" ocaml.version && !(lib.versionOlder "5.0" ocaml.version) then
        builtins.fetchurl {
          url = "https://github.com/ocaml/ocaml-lsp/releases/download/1.21.0-4.14/lsp-1.21.0-4.14.tbz";
          sha256 = "1v1pjrixy5h65bwrlg1i03h0j6p6xcl8q8718r3ns4bj5dvr3ppj";
        }
      else
        o.src;
  });

  kafka = buildDunePackage {
    pname = "kafka";
    version = "0.5";

    src = fetchFromGitHub {
      owner = "anmonteiro";
      repo = "ocaml-kafka";
      # https://github.com/anmonteiro/ocaml-kafka/tree/anmonteiro/eio
      rev = "b3497434003a63be349fd413b3f4a7bd9613e33b";
      hash = "sha256-vinwVYDCHdPXvQ4z4nMnaV/9q8fboF6qKp7XHtV3Ow8=";
    };

    nativeBuildInputs = [ pkg-config ];
    hardeningDisable = [ "strictoverflow" ];
    propagatedBuildInputs = [
      rdkafka-oc
      zlib-oc
      dune-configurator
    ];

    meta = with lib; {
      homepage = "https://github.com/didier-wenzek/ocaml-kafka";
      description = "OCaml bindings for Kafka";
      license = licenses.mit;
      maintainers = [ maintainers.vbgl ];
    };
  };

  kafka_async = buildDunePackage {
    pname = "kafka_async";
    inherit (kafka) src version;
    propagatedBuildInputs = [
      async
      kafka
    ];
    hardeningDisable = [ "strictoverflow" ];
  };

  kafka_lwt = buildDunePackage {
    pname = "kafka_lwt";
    hardeningDisable = [ "strictoverflow" ];

    inherit (kafka) version src;

    buildInputs = [ cmdliner ];

    propagatedBuildInputs = [
      kafka
      lwt
    ];

    meta = kafka.meta // {
      description = "OCaml bindings for Kafka, Lwt bindings";
    };
  };

  kapla = if lib.versionAtLeast ocaml.version "5.2" then osuper.kapla else null;

  # Added by the ocaml5.nix
  kcas = null;

  lablgtk3 = osuper.lablgtk3.overrideAttrs (_: {
    # https://github.com/garrigue/lablgtk/pull/175
    src = fetchFromGitHub {
      owner = "garrigue";
      repo = "lablgtk";
      rev = "e0cd3a721b385623fe1c42e08e72f914ae64d1a4";
      hash = "sha256-yOsKaXbbgLnMHKFbvFtnydymJC9wi4+I5aY75mpe/Lc=";
    };
  });

  lacaml = osuper.lacaml.overrideAttrs (_: {
    postPatch =
      if lib.versionAtLeast ocaml.version "5.0" then
        ''
          substituteInPlace src/dune --replace-fail " bigarray" ""
        ''
      else
        "";
  });

  lambda-term = osuper.lambda-term.overrideAttrs (_: {
    dontGzipMan = true;
  });

  landmarks-ppx = disableTests osuper.landmarks-ppx;

  letters = osuper.letters.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      # Colombe 0.13's address conversions no longer return a result.
      substituteInPlace lib/letters.ml \
        --replace-fail 'Colombe_emile.to_forward_path mailbox' \
          'Ok (Colombe_emile.to_forward_path mailbox)' \
        --replace-fail 'Colombe_emile.to_reverse_path from_mailbox' \
          'Ok (Colombe_emile.to_reverse_path from_mailbox)'
    '';
  });

  lev = buildDunePackage {
    pname = "lev";
    version = "n/a";
    src = fetchFromGitHub {
      "owner" = "rgrinberg";
      repo = "lev";
      rev = "af36565cd76abe351b0be978c20c2768b1a334bb";
      hash = "sha256-BnCx7AbvtgahCjIomumyewNmDrHaCZ6Qdwk3/qUdG3M=";
    };
    buildInputs = [ libev-oc ];
  };
  lev-fiber = buildDunePackage {
    pname = "lev-fiber";
    inherit (lev) version src;
    propagatedBuildInputs = [
      lev
      dyn
      fiber
      stdune
    ];
    checkInputs = [ ppx_expect ];
  };
  lev-fiber-csexp = buildDunePackage {
    pname = "lev-fiber";
    inherit (lev) version src;
    propagatedBuildInputs = [
      lev-fiber
      csexp
    ];
  };

  lilv = osuper.lilv.overrideAttrs (old: {
    version = "0.2.1";
    src = fetchurl {
      url = "https://github.com/savonet/ocaml-lilv/archive/refs/tags/v0.2.1.tar.gz";
      hash = "sha256-WlNk3/2GnWlarPzJ5T1EhvmjT1R4Oxesv7qNKOmpub8=";
    };
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkg-config ];
  });

  linol-eio = if lib.versionAtLeast ocaml.version "5.0" then osuper.linol-eio else null;

  lo = osuper.lo.overrideAttrs (_: {
    env = lib.optionalAttrs stdenv.cc.isGNU {
      NIX_CFLAGS_COMPILE = "-Wno-error=incompatible-pointer-types";
    };
  });

  logs = osuper.logs.override { jsooSupport = false; };

  logs-ppx = callPackage ./logs-ppx { };
  lmdb = buildDunePackage {
    pname = "lmdb";
    version = "1.0";
    src = fetchFromGitHub {
      owner = "Drup";
      repo = "ocaml-lmdb";
      rev = "1.0";
      sha256 = "sha256-NbiM7xNpuihzqAMiAaYXVeItspWufnr1/e3WZEkMhsA=";
    };
    nativeBuildInputs = [ pkg-config ];
    buildInputs = [
      lmdb-pkg
      dune-configurator
    ];
    propagatedBuildInputs = [ bigstringaf ];
  };

  luv_unix = buildDunePackage {
    pname = "luv_unix";
    inherit (luv) version src;
    propagatedBuildInputs = [ luv ];
  };

  lem = osuper.lem.overrideAttrs (_: {
    version = "2026-05-01";
    src = fetchurl {
      url = "https://github.com/rems-project/lem/archive/refs/tags/2026-05-01.tar.gz";
      hash = "sha256-h3guCIdhPV7D1Sgxdi9FN81G9IF7A+w36Agx9SpbfwM=";
    };
  });

  lwt = osuper.lwt.override {
    libev = libev-oc;
    # Keep the runtime on the same release as lwt_ppx on older OCaml versions.
    ppxlib = ppxlib_gt_0_37;
  };

  lwt_ppx = osuper.lwt_ppx.overrideAttrs (_: {
    propagatedBuildInputs = [
      lwt
      ppxlib_gt_0_37
    ];
  });

  lwt_log = osuper.lwt_log.overrideAttrs (_: {
    version = "1.1.3";
    src = fetchurl {
      url = "https://github.com/ocsigen/lwt_log/archive/refs/tags/1.1.3.tar.gz";
      hash = "sha256-+Q7ZIQ6YmuFEtsRPtXl0z6mbIvhpFlMHUSd6KtUPKXM=";
    };
    meta.broken = false;
  });

  lwt-watcher = osuper.lwt-watcher.overrideAttrs (_: {
    src = builtins.fetchurl {
      url = "https://gitlab.com/nomadic-labs/lwt-watcher/-/archive/70f826c503cc094ed2de3aa81fa385ea9fddb903.tar.gz";
      sha256 = "0q1qdmagldhwrcqiinsfag6zxcn5wbvn2p10wpyi8rgk27q3l8sk";
    };
  });

  # Use the runtime's exception filter, missing from Nixpkgs' Lwt 5.6 source.
  lwt_react = osuper.lwt_react.overrideAttrs (_: {
    inherit (lwt) src;
  });

  lz4 = buildDunePackage {
    pname = "lz4";
    version = "1.3.0";
    src = builtins.fetchurl {
      url = "https://github.com/whitequark/ocaml-lz4/releases/download/v1.3.0/lz4-1.3.0.tbz";
      sha256 = "13i4fjvhybnys1x7fjf5k07abq9khh68zr4pqy72si0n740d5frw";
    };
    propagatedBuildInputs = [
      dune-configurator
      ctypes
      lz4-oc
    ];
  };

  markup-lwt = buildDunePackage {
    pname = "markup-lwt";
    inherit (markup) src version;
    propagatedBuildInputs = [
      markup
      lwt
    ];
  };

  mosaic = osuper.mosaic.overrideAttrs (old: {
    checkInputs = old.checkInputs ++ [
      eio_main
      lwt
    ];
  });

  matrix = osuper.matrix.overrideAttrs (old: {
    nativeCheckInputs = (old.nativeCheckInputs or [ ]) ++ [ buildPackages.unixtools.ps ];
    # The macOS sandbox denies ps access to process CPU time.
    postPatch =
      (old.postPatch or "")
      + lib.optionalString (lib.versionAtLeast old.version "0.3") ''
        substituteInPlace packages/matrix/test/test_pty.ml \
          --replace-fail '#!/bin/sh' '#!${stdenv.shell}'
      ''
      + lib.optionalString stdenv.hostPlatform.isDarwin ''
        substituteInPlace packages/matrix/test/test_runtime_pty.ml \
          --replace-fail 'test "SIGTSTP stops the job" test_sigtstp_stops_the_job;' "" \
          --replace-fail $'test "continued in the background, it stops again"\n                  test_background_continue_stops_again;' ""
      '';
  });

  matrix-common = callPackage ./matrix { };
  matrix-ctos = callPackage ./matrix/ctos.nix { };
  matrix-stos = callPackage ./matrix/stos.nix { };

  # Break the attempt to reduce `mdx`'s closure size by adding a different
  # `logs` override, which breaks anything that uses logs (with OCaml package
  # conflicts)
  # https://github.com/NixOS/nixpkgs/blob/f6ed1c3c/pkgs/top-level/ocaml-packages.nix#L1035-L1037
  mdx = (osuper.mdx.override { inherit logs; }).overrideAttrs (_: {
    version = "2.7.0";
    name = "ocaml${ocaml.version}-mdx-2.7.0";
    src = builtins.fetchurl {
      url = "https://github.com/realworldocaml/mdx/releases/download/2.7.0/mdx-2.7.0.tbz";
      sha256 = "0pr6nyndzgwlyxw69fmkz7z74mv5v9akrvd0p323l5sxw2vsxzg2";
    };

    doCheck = false;
  });

  melange-json-native = buildDunePackage {
    pname = "melange-json-native";
    version = "1.3.0";
    src = fetchFromGitHub {
      owner = "melange-community";
      repo = "melange-json";
      rev = "d6ca192bc6885933fe75fb200810687d820c4c04";
      hash = "sha256-n60dljIfXIXrUtDZZ9oa58e0HwyEK92cfIodqfQvXHA=";
    };
    buildInputs = [ ppxlib_gt_0_37 ];
    propagatedBuildInputs = [
      yojson
    ];
  };

  mirage-channel = buildDunePackage rec {
    pname = "mirage-channel";
    version = "4.1.0";

    minimalOCamlVersion = "4.07";
    duneVersion = "3";

    src = builtins.fetchurl {
      url = "https://github.com/mirage/mirage-channel/releases/download/v${version}/mirage-channel-${version}.tbz";
      sha256 = "0011lzyxkwz3bwcb2cqbll707rkqh48j1d3jf26rgxfxsi8nh5xh";
    };

    propagatedBuildInputs = [
      cstruct
      logs
      lwt
      mirage-flow
    ];

    meta = {
      description = "Buffered channels for MirageOS FLOW types";
      license = lib.licenses.isc;
      maintainers = [ lib.maintainers.anmonteiro ];
      homepage = "https://github.com/mirage/mirage-channel";
    };
  };

  mirage-crypto-pk = osuper.mirage-crypto-pk.override { gmp = gmp-oc; };
  mirage-crypto-ec = osuper.mirage-crypto-ec.overrideAttrs (o: {
    checkInputs = [
      ppxlib
      alcotest
      asn1-combinators
      ohex
      ounit2
      ppx_deriving_yojson
      ppx_deriving
      yojson
    ];
  });
  mirage-crypto-rng = disableTests osuper.mirage-crypto-rng;

  mirage-net-xen = osuper.mirage-net-xen.overrideAttrs (old: {
    version = "2.1.9";
    src = fetchurl {
      url = "https://github.com/mirage/mirage-net-xen/releases/download/v2.1.9/mirage-net-xen-2.1.9.tbz";
      hash = "sha256-a0wwU15OG254aNLHCTFjeRNt6ruhRuGnAP9z3SwoOnE=";
    };
    propagatedBuildInputs = old.propagatedBuildInputs ++ [ macaddr ];
  });

  mirage-kv-unix = buildDunePackage {
    pname = "mirage-kv-unix";
    version = "3.0.0";
    src = builtins.fetchurl {
      url = "https://github.com/mirage/mirage-kv-unix/releases/download/v3.0.0/mirage-kv-unix-3.0.0.tbz";
      sha256 = "1ian5bb4xhxv902lnn94pzwncqy89asyvmkr8jyrzqml3575923y";
    };
    propagatedBuildInputs = [ mirage-kv ];
    doCheck = true;
    checkInputs = [
      alcotest
      cstruct
      mirage-clock-unix
    ];
  };

  mirage-kv-mem = buildDunePackage {
    pname = "mirage-kv-mem";
    version = "3.2.1";
    src = builtins.fetchurl {
      url = "https://github.com/mirage/mirage-kv-mem/releases/download/v3.2.1/mirage-kv-mem-3.2.1.tbz";
      sha256 = "07qr508kb4v9acybncz395p0mnlakib3r8wx5gk7sxdxhmic1z59";
    };
    propagatedBuildInputs = [
      optint
      mirage-kv
      fmt
      ptime
      mirage-clock
    ];
  };

  mrmime = osuper.mrmime.overrideAttrs (old: {
    version = "0.8.1";
    src = fetchurl {
      url = "https://github.com/mirage/mrmime/releases/download/v0.8.1/mrmime-0.8.1.tbz";
      hash = "sha256-zeDioaOS+codGPDKSYmC9tag782rrNolKBFspYNFvA4=";
    };
    propagatedBuildInputs =
      lib.subtractLists [ bigarray-overlap bigstringaf ] old.propagatedBuildInputs
      ++ [ bstr ];
    checkInputs = old.checkInputs ++ [
      ocplib-endian
      crowbar
      lwt
      logs
    ];
    doCheck = true;
  });

  # ALSA is an optional backend and is only available on Linux.
  mm =
    (osuper.mm.override { alsa = if stdenv.hostPlatform.isLinux then alsa else null; }).overrideAttrs
      (_: {
        version = "0.8.8";
        src = fetchurl {
          url = "https://github.com/savonet/ocaml-mm/archive/refs/tags/v0.8.8.tar.gz";
          hash = "sha256-kjyfZefq3E/Uo8YUmm7h1KQoX9CwyMnvinmGbnBLHyQ=";
        };
      });

  msat = osuper.msat.overrideAttrs (o: {
    postPatch = (o.postPatch or "") + ''
      substituteInPlace dune \
        --replace-fail '(deps README.md src/core/msat.cma src/sat/msat_sat.cma (source_tree src))' \
          '(deps (package msat) README.md src/core/msat.cma src/sat/msat_sat.cma (source_tree src))'
    '';
  });

  miou =
    if lib.versionOlder ocaml.version "5.2" then
      buildDunePackage {
        pname = "miou";
        version = "0.9.0";
        minimalOCamlVersion = "5.1";
        src = builtins.fetchurl {
          url = "https://github.com/robur-coop/miou/releases/download/v0.9.0/miou-0.9.0.tbz";
          sha256 = "sha256-/rmbvYOm/zmbXxquCQfP195dVVAzAa3d5etlPMkcOKE=";
        };
        buildInputs = [ dune-configurator ];
      }
    else
      osuper.miou.overrideAttrs {
        version = "0.10.3";
        src = fetchurl {
          url = "https://github.com/robur-coop/miou/releases/download/v0.10.3/miou-0.10.3.tbz";
          hash = "sha256-xIZSrtgp0bKTSDLHUKO+PGdSYBeu9C7vs7PpqDkpnLs=";
        };
      };

  mlsolver = buildDunePackage {
    pname = "mlsolver";
    version = "1.6.1";
    minimalOCamlVersion = "4.12";
    src = fetchurl {
      url = "https://github.com/tcsprojects/mlsolver/archive/refs/tags/v1.6.1.tar.gz";
      hash = "sha256-4RTK52q02u58NNCkS0td6LZWbF2E3NZ1BQn5eN7jbDk=";
    };
    propagatedBuildInputs = [
      extlib
      ocaml-sat-solvers
      pgsolver
      tcs-lib
    ];
    doCheck = true;
    meta = {
      description = "Satisfiability and validity solver for modal fixpoint logics";
      homepage = "https://github.com/tcsprojects/mlsolver";
      license = lib.licenses.bsd3;
      mainProgram = "mlsolver";
    };
  };

  mlx = osuper.mlx.override { ppxlib = ppxlib_gt_0_37; };

  ocamlmerlin-mlx = osuper.ocamlmerlin-mlx.override { ppxlib = ppxlib_gt_0_37; };

  ocamlformat-mlx-lib = osuper.ocamlformat-mlx-lib.overrideAttrs (old: {
    propagatedBuildInputs = old.propagatedBuildInputs ++ [ uutf ];
  });

  mustache = osuper.mustache.overrideAttrs (o: {
    src = fetchFromGitHub {
      owner = "rgrinberg";
      repo = "ocaml-mustache";
      rev = "d0c45499f9a5ee91c38cf605ae20ecee47142fd8";
      sha256 = "sha256-TOgN4dhI7yjP4cm7q/yvVOtauXMnKOCdMjAgVNzNvSA=";
    };

    propagatedBuildInputs = o.propagatedBuildInputs ++ [ cmdliner ];
    postPatch = ''
      rm -rf bin/dune
      rm -rf bin/mustache_cli.ml
    '';
  });

  melange =
    # No version supported on 5.0
    if
      (lib.versionAtLeast ocaml.version "4.14" && !(lib.versionAtLeast ocaml.version "5.0"))
      || lib.versionAtLeast ocaml.version "5.1"
    then
      callPackage ./melange {
        ppxlib = ppxlib_gt_0_37;
      }
    else
      null;

  menhirCST = buildDunePackage {
    pname = "menhirCST";
    inherit (menhirLib) version src;
  };
  menhir = osuper.menhir.overrideAttrs (o: {
    buildInputs = o.buildInputs ++ [ menhirCST ];
  });
  menhirLib = osuper.menhirLib.overrideAttrs (_: {
    src = builtins.fetchurl {
      url = "https://anmonteiro.s3.eu-west-3.amazonaws.com/menhir-20260209-0c6d021629bafa2fa32302d01d9594d2a026ec75.tar.gz";
      sha256 = "1wz4bp1b5ba75f8xwlgzplqd8q4a6b6pg0pb0wsmn7bx0i5l3w39";
    };
  });

  merlin-lib = callPackage ./merlin/lib.nix { };
  dot-merlin-reader = callPackage ./merlin/dot-merlin.nix { };
  merlin = callPackage ./merlin { };

  metapp = buildDunePackage {
    pname = "metapp";
    version = "0.4.4";
    src = fetchFromGitHub {
      owner = "thierry-martinez";
      repo = "metapp";
      rev = "26e20714348607cec5d978808e666ed414ba092b";
      hash = "sha256-5h7uFPbVtp8A0PbTc+JGlv8H/6xQ1QjwNeRiImAHcfU=";
    };
    propagatedBuildInputs = [
      ppxlib
      stdcompat
      findlib
    ];
  };

  mew = osuper.mew.overrideAttrs (_: {
    propagatedBuildInputs = [ trie ];
    postPatch = ''
      substituteInPlace src/dune --replace-fail "result" ""
    '';
  });

  mmap = osuper.mmap.overrideAttrs (o: {
    src = fetchFromGitHub {
      owner = "mirage";
      repo = "mmap";
      rev = "41596aa";
      sha256 = "sha256-3sx0Wy8XMiW3gpnEo6s2ENP/X1dSSC6NE9SrJex84Kk=";
    };
  });

  mirage-xen = osuper.mirage-xen.overrideAttrs (old: {
    version = "9.0.1";
    src = fetchurl {
      url = "https://github.com/mirage/mirage-xen/releases/download/v9.0.1/mirage-xen-9.0.1.tbz";
      hash = "sha256-9g0ELg8APIufUIIeBPhZs28C7KJ/NhgwpfcVAILzM+M=";
    };
    propagatedBuildInputs = lib.remove mirage-profile old.propagatedBuildInputs ++ [
      metrics
      metrics-lwt
      mirage-sleep
    ];
  });

  morbig = osuper.morbig.overrideAttrs (_: {
    postPatch = ''
      substituteInPlace src/jsonHelpers.ml --replace-fail \
        "Ppx_deriving_yojson_runtime.Result." ""
    '';
    buildInputs = [ ppxlib ];
    meta = (osuper.morbig.meta or { }) // {
      broken = lib.versionAtLeast ocaml.version "5.2";
    };
  });
  name_matcher_parser = osuper.name_matcher_parser.overrideAttrs (_: {
    buildInputs = [ ppxlib ];
  });

  mongo = callPackage ./mongo { };
  mongo-lwt = callPackage ./mongo/lwt.nix { };
  mongo-lwt-unix = callPackage ./mongo/lwt-unix.nix { };
  ppx_deriving_bson = callPackage ./mongo/ppx.nix { };
  bson = callPackage ./mongo/bson.nix { };

  multipart_form = callPackage ./multipart_form { };
  multipart_form-lwt = callPackage ./multipart_form/lwt.nix { };
  multipart_form-eio =
    if lib.versionAtLeast ocaml.version "5.0" then osuper.multipart_form-eio else null;

  multicore-bench = if lib.versionAtLeast ocaml.version "5.0" then osuper.multicore-bench else null;

  nanoid = buildDunePackage {
    pname = "nanoid";
    version = "dev";
    src = fetchFromGitHub {
      owner = "routineco";
      repo = "ocaml-nanoid";
      rev = "fb0f4f3262d33d537c9465262264c7d9b5621ee0";
      hash = "sha256-Qzxi6xva+UagziX54ttZq290Nkexh3HEikwHxlkyUM0=";
    };
    propagatedBuildInputs = [ mirage-crypto-rng ];
    checkInputs = [ alcotest ];
    doCheck = true;
  };

  neo4j_packstream = buildDunePackage {
    pname = "neo4j_packstream";
    version = "0.6.0";
    minimalOCamlVersion = "4.14";
    src = fetchurl {
      url = "https://github.com/jeong-sik/ocaml-neo4j-bolt/archive/refs/tags/v0.6.0.tar.gz";
      hash = "sha256-KO5OqxrjLj7GW6U3sjA8AXdV09iOojxdONXLDpAwNZc=";
    };
    doCheck = true;
    meta = {
      description = "PackStream binary serialization for the Neo4j Bolt protocol";
      homepage = "https://github.com/jeong-sik/ocaml-neo4j-bolt";
      license = lib.licenses.mit;
    };
  };

  neo4j_bolt_common = buildDunePackage {
    pname = "neo4j_bolt_common";
    inherit (neo4j_packstream) version src;
    minimalOCamlVersion = "4.14";
    doCheck = true;
    checkInputs = [ alcotest ];
    meta = neo4j_packstream.meta // {
      description = "Shared utilities for Neo4j Bolt clients";
    };
  };

  neo4j_bolt = buildDunePackage {
    pname = "neo4j_bolt";
    inherit (neo4j_packstream) version src;
    minimalOCamlVersion = "4.14";
    buildInputs = [ lwt_ppx ];
    propagatedBuildInputs = [
      neo4j_bolt_common
      neo4j_packstream
      lwt
      lwt_ssl
      ssl
      yojson
    ];
    doCheck = true;
    checkInputs = [ alcotest ];
    meta = neo4j_packstream.meta // {
      description = "Neo4j Bolt client for Lwt";
    };
  };

  npy = osuper.npy.overrideAttrs (_: {
    postPatch = ''
      substituteInPlace src/dune --replace-fail " bigarray" ""
    '';
  });

  nonstd = buildDunePackage {
    pname = "nonstd";
    version = "0.0.3";

    minimalOCamlVersion = "4.02";

    src = fetchFromBitbucket {
      owner = "smondet";
      repo = "nonstd";
      rev = "nonstd.0.0.3";
      hash = "sha256-hkh0zpJXrvafH+q5a9YkBdjIE1uWBRmT2A5VHjPjkjE=";
    };

    postPatch = "echo '(lang dune 2.0)' > dune-project";
    doCheck = true;

    meta = with lib; {
      homepage = "https://bitbucket.org/smondet/nonstd";
      description = "Non-standard mini-library";
      license = licenses.isc;
      maintainers = [ maintainers.alexfmpe ];
    };
  };

  num = osuper.num.overrideAttrs (_: {
    buildFlags = [ "opam-modern" ];
    installPhase = ''
      # Not sure if this is entirely correct, but opaline doesn't like `lib_root`
      substituteInPlace num.install --replace-fail lib_root lib
      ${opaline}/bin/opaline -prefix $out -libdir $OCAMLFIND_DESTDIR num.install
    '';
  });

  ocaml = (osuper.ocaml.override { flambdaSupport = true; }).overrideAttrs (o: {
    doCheck = false;
    buildPhase = ''
      make defaultentry -j$NIX_BUILD_CORES
    '';
    configurePlatforms =
      if stdenv.hostPlatform.isDarwin && stdenv.hostPlatform.isAarch64 then
        # nixpkgs avoids host/target here because OCaml then looks for
        # aarch64-apple-darwin-clang. Still pass build so config.guess does not
        # bake the Darwin kernel version into compiler-libs' Config module.
        [ "build" ]
      else
        o.configurePlatforms;
  });

  ocaml-index =
    if lib.versionAtLeast ocaml.version "5.2" then callPackage ./ocaml-index { } else null;

  ocaml-protoc = disableTests osuper.ocaml-protoc;

  ocamlfuse = osuper.ocamlfuse.overrideAttrs (_: {
    meta = {
      platforms = lib.platforms.all;
    };
  });

  # Ocamlnet 4.1.9 uses the Nettle 3 API in its GnuTLS bindings.
  ocamlnet = osuper.ocamlnet.override (old: {
    gnutls = old.gnutls.override { nettle = nettle_3; };
  });

  oxenstored =
    if
      lib.meta.availableOn stdenv.hostPlatform xen && lib.elem ocaml (xen.nativeBuildInputs or [ ])
    then
      osuper.oxenstored
    else
      null;

  ocsigen-ppx-rpc = osuper.ocsigen-ppx-rpc.override { ppxlib = ppxlib_gt_0_37; };

  ocsigen-start = osuper.ocsigen-start.overrideAttrs (old: {
    propagatedBuildInputs = old.propagatedBuildInputs ++ [
      (ocsigen-i18n.override { ocamlPackages = oself; })
      ocsipersist-pgsql-config
      re
    ];
  });

  ocsigen-toolkit = osuper.ocsigen-toolkit.overrideAttrs (_: {
    minimalOCamlVersion = "5.1";
  });

  ocsipersist-lib = osuper.ocsipersist-lib.overrideAttrs (o: {
    nativeBuildInputs = (o.nativeBuildInputs or [ ]) ++ [ lwt_ppx ];
  });

  ocaml_libvirt = osuper.ocaml_libvirt.override {
    libvirt = disableTests libvirt;
  };

  otoml = osuper.otoml.overrideAttrs (_: {
    version = "2.0.0";
    src = fetchurl {
      url = "https://github.com/dmbaturin/otoml/archive/refs/tags/2.0.0.tar.gz";
      hash = "sha256-Ed1/ZxplB/+i3zsMWqha/i2dOz3qQSsW4XxCruC+XYI=";
    };
    minimalOCamlVersion = "4.14";
    # The release includes the fix for Menhir's removed stack API.
    patches = [ ];
    propagatedBuildInputs = [ menhirLib ];
    doCheck = true;
    checkInputs = [ ounit2 ];
  });

  ocaml-migrate-types = callPackage ./ocaml-migrate-types { };

  tw = osuper.tw.overrideAttrs (old: {
    # The release archive embeds the CLI version in dune-project.
    version = "1.3.1";
    src = fetchurl {
      url = "https://github.com/samoht/tw/releases/download/1.3.1/tw-1.3.1.tbz";
      hash = "sha256-lZ0b7QgGtjuKTdXFgPpjFdsW8ER6PkAInaanO2/0Uh4=";
    };
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ js_of_ocaml-compiler ];
    propagatedBuildInputs = old.propagatedBuildInputs ++ [
      brr
      dune-build-info
      fmt
      js_of_ocaml
      re
      uutf
    ];
  });

  typedppxlib = callPackage ./typedppxlib { };
  ppx_debug = callPackage ./typedppxlib/ppx_debug.nix { };

  ocamlbuild = osuper.ocamlbuild.overrideAttrs (o: {
    nativeBuildInputs = o.nativeBuildInputs ++ [ makeWrapper ];

    # OCamlbuild needs to find the native toolchain when cross compiling (to
    # link myocamlbuild programs)
    postFixup = ''
      wrapProgram $out/bin/ocamlbuild \
        --suffix PATH : "${buildPackages.stdenv.cc}/bin"
    '';
  });

  ocaml-lsp = osuper.ocaml-lsp.overrideAttrs (o: {
    patches =
      if lib.versionOlder "5.1" ocaml.version && !(lib.versionOlder "5.2" ocaml.version) then
        [ ./ocaml-lsp-1.21.patch ]
      else if (lib.versionOlder "4.14" ocaml.version && !lib.versionOlder "5.4" ocaml.version) then
        [ ./ocaml-lsp.patch ]
      else if lib.versionAtLeast ocaml.version "5.4" && lib.versionOlder ocaml.version "5.5" then
        [ ./ocaml-lsp-1.26-no-stdune-env.patch ]
      else
        [ ];
    postPatch = ''
      ${o.postPatch or ""}
      ${
        if lib.versionOlder "5.1" ocaml.version && !(lib.versionOlder "5.3" ocaml.version) then
          ''
            substituteInPlace \
              "ocaml-lsp-server/src/compl.ml" \
                --replace-fail String.is_suffix String.ends_with
            substituteInPlace \
              "ocaml-lsp-server/src/dune.ml" \
              "ocaml-lsp-server/src/code_actions/action_add_rec.ml" \
              "ocaml-lsp-server/src/compl.ml" \
              "ocaml-lsp-server/src/diagnostics.ml" \
              "ocaml-lsp-server/src/code_actions/diagnostic_util.ml" \
                --replace-fail String.is_prefix String.starts_with
          ''
        else
          ""
      }
      ${
        if lib.versionOlder "4.14" ocaml.version && lib.versionOlder ocaml.version "5.5" then
          ''
            substituteInPlace ocaml-lsp-server/src/import.ml \
              --replace-fail "  module Pid = Pid" ""

            substituteInPlace ocaml-lsp-server/src/diagnostics.ml \
              --replace-fail "{ pid : Pid.t" "{ pid : int" \
              --replace-fail 'sprintf "dune (pid=%d)" (Pid.to_int pid)' \
                'sprintf "dune (pid=%d)" pid'

            substituteInPlace ocaml-lsp-server/src/diagnostics.mli \
              --replace-fail "val gen : Pid.t -> t" "val gen : int -> t"

            substituteInPlace ocaml-lsp-server/src/dune.ml \
              --replace-fail \
                "Diagnostics.Dune.gen (Pid.of_int (Registry.Dune.pid source))" \
                "Diagnostics.Dune.gen (Registry.Dune.pid source)"

            substituteInPlace ocaml-lsp-server/src/merlin_config.ml \
              --replace-fail "{ pid : Pid.t" "{ pid : int" \
              --replace-fail '"pid", Pid.to_dyn pid' '"pid", int pid' \
              --replace-fail "Lev_fiber.waitpid ~pid:(Pid.to_int t.pid)" \
                "Lev_fiber.waitpid ~pid:t.pid" \
              --replace-fail "Pid.of_int" "" \
              --replace-fail "Pid.to_int running.process.pid" "running.process.pid"

            substituteInPlace ocaml-lsp-server/src/ocamlformat.ml \
              --replace-fail "      |> Stdune.Pid.of_int" "" \
              --replace-fail "Lev_fiber.waitpid ~pid:(Pid.to_int pid)" \
                "Lev_fiber.waitpid ~pid"
            ${
              if lib.versionOlder "5.1" ocaml.version && lib.versionOlder ocaml.version "5.2" then
                ''
                  substituteInPlace ocaml-lsp-server/src/ocamlformat.ml \
                    --replace-fail "Unix.kill (Pid.to_int pid) Sys.sigint" \
                      "Unix.kill pid Sys.sigint"
                ''
              else
                ''
                  substituteInPlace ocaml-lsp-server/src/ocamlformat.ml \
                    --replace-fail "Unix.kill (Pid.to_int pid) Sys.sigterm" \
                      "Unix.kill pid Sys.sigterm"
                ''
            }

            substituteInPlace ocaml-lsp-server/src/ocamlformat_rpc.ml \
              --replace-fail "val pid : t -> Pid.t" "val pid : t -> int" \
              --replace-fail "{ pid : Pid.t" "{ pid : int" \
              --replace-fail "{ pid = Pid.of_int pid; session; client }" \
                "{ pid; session; client }" \
              --replace-fail "Lev_fiber.waitpid ~pid:(Pid.to_int pid)" \
                "Lev_fiber.waitpid ~pid" \
              --replace-fail "Pid.to_int (Process.pid process)" "Process.pid process"

            substituteInPlace submodules/lev/lev-fiber/src/lev_fiber.ml \
              --replace-fail "type process = { pid : Pid.t; ivar : Unix.process_status Fiber.Ivar.t }" \
                "type process = { pid : int; ivar : Unix.process_status Fiber.Ivar.t }" \
              --replace-fail "type t = { loop : Lev.Loop.t; active : (Pid.t, process) Table.t }" \
                "type t = { loop : Lev.Loop.t; active : (int, process) Table.t }" \
              --replace-fail "Table.create (module Pid) 16" "Table.create (module Int) 16" \
              --replace-fail "Unix.waitpid [ WNOHANG ] (Pid.to_int pid)" \
                "Unix.waitpid [ WNOHANG ] pid" \
              --replace-fail "  let pid = Pid.of_int pid in" ""
          ''
        else
          ""
      }
      ${
        if
          lib.versionOlder "5.2" ocaml.version
          || (lib.versionOlder "4.14" ocaml.version && !(lib.versionOlder "5.0" ocaml.version))
        then
          ""
        else
          ''
            substituteInPlace ocaml-lsp-server/src/merlin_config.ml --replace-fail \
              '| `ERROR_MSG' '| `SOURCE_ROOT _ | `UNIT_NAME _ | `WRAPPING_PREFIX _ -> assert false | `ERROR_MSG'

            substituteInPlace \
              "ocaml-lsp-server/src/rename.ml" \
              "ocaml-lsp-server/src/ocaml_lsp_server.ml" --replace-fail \
              'List.map locs' 'List.map (fst locs)'

            substituteInPlace \
              "ocaml-lsp-server/src/ocaml_lsp_server.ml" --replace-fail \
              'List.filter_map locs' 'List.filter_map (fst locs)'

            substituteInPlace \
              "ocaml-lsp-server/src/ocaml_lsp_server.ml" --replace-fail \
              'List.find_opt locs' 'List.find_opt (fst locs)'
          ''
      }
    '';
  });

  ocaml-recovery-parser = osuper.ocaml-recovery-parser.overrideAttrs (o: {
    postPatch = ''
      substituteInPlace "menhir-recover/emitter.ml" --replace-fail \
        "String.capitalize" "String.capitalize_ascii"
    '';
  });

  ocaml-solo5 = osuper.ocaml-solo5.overrideAttrs (o: {
    nativeBuildInputs = o.nativeBuildInputs ++ [ super-opam.installer ];

    # The Solo5 compiler must read the native dependencies' .cmx files.
    configureFlags =
      o.configureFlags
      ++ lib.optional (lib.elem "--enable-flambda" ocaml.configureFlags) "--ocaml-configure-option=--enable-flambda";

    # Autoconf otherwise picks the unwrapped, triplet-prefixed GCC on ARM.
    env = (o.env or { }) // {
      CC_FOR_BUILD = "${buildPackages.stdenv.cc}/bin/cc";
    };

    # Our compiler source is already unpacked.
    postPatch = ''
      cp -R ${ocaml.src} ocaml
      chmod -R u+w ocaml
      for p in patches/${lib.versions.majorMinor ocaml.version}/*; do
        patch -d ocaml -p1 < "$p"
      done
    '';
  });

  ocaml_gettext = osuper.ocaml_gettext.overrideAttrs (o: {
    src =
      if lib.versionAtLeast ocaml.version "5.4" then
        fetchFromGitHub {
          owner = "gildor478";
          repo = "ocaml-gettext";
          rev = "5d521981e39dcaeada6bbe7b15c5432d6de5d33c";
          hash = "sha256-A1vab/YdtOu23YqxwPeIZV5d0DlHjjsQS2yucTzhSgQ=";
        }
      else
        builtins.fetchurl {
          url = "https://github.com/gildor478/ocaml-gettext/releases/download/v0.5.0/gettext-0.5.0.tbz";
          sha256 = "0pagwd88fj14375d1bn232y5sdxl8bllpghj4f787w9abgsrvp88";
        };
    propagatedBuildInputs = o.propagatedBuildInputs ++ [ dune-site ];
  });

  ocplib-simplex = disableTests osuper.ocplib-simplex;

  ocf = osuper.ocf.overrideAttrs (_: {
    version = "1.0.0";
    src = fetchurl {
      url = "https://zoggy.frama.io/ocf/releases/ocf-1.0.0.tar.bz2";
      hash = "sha256-XkY9jwCMogwnPAOTQWH0TFtirmXcNwFfI1Bvz5wBLbQ=";
    };
    minimalOCamlVersion = "4.12";
    patches = [ ];
  });

  ocf_ppx = osuper.ocf_ppx.overrideAttrs (_: {
    # Ocf 1.0.0 includes the ppxlib compatibility fix.
    patches = [ ];
  });

  ocurl = (osuper.ocurl.override { curl = curl-oc; }).overrideAttrs (_: {
    propagatedBuildInputs = [ curl-oc ];
  });

  odep = buildDunePackage {
    pname = "odep";
    version = "0.2.2";
    src = fetchurl {
      url = "https://github.com/sim642/odep/releases/download/0.2.2/odep-0.2.2.tbz";
      hash = "sha256-hbznLAiuRpnb6vMn7Zlw2vLVTVWtN/qI6CMhnUwiAzM=";
    };
    buildInputs = [
      ppxlib
      ppx_deriving
      ppx_sexp_conv
    ];
    propagatedBuildInputs = [
      bos
      findlib
      opam-state
      parsexp
      sexplib
      cmdliner
    ];
  };

  odoc = osuper.odoc.overrideAttrs (_: {
    checkInputs = [
      bos
      sexplib0
      yojson
    ];
  });

  odoc-md = buildDunePackage {
    pname = "odoc-md";
    inherit (odoc) version src;
    minimalOCamlVersion = "4.14";
    # odoc's libraries need its private build inputs when linked into odoc-md.
    buildInputs = [
      cmarkit
      odoc
    ]
    ++ odoc.buildInputs;
    meta = {
      inherit (odoc.meta) homepage license changelog;
      description = "Markdown support for odoc";
      mainProgram = "odoc-md";
    };
  };

  odoc-parser = osuper.odoc-parser.overrideAttrs (old: rec {
    version = "3.3.0";
    src = fetchurl {
      url = "https://github.com/ocaml/odoc/releases/download/${version}/odoc-${version}.tbz";
      hash = "sha256-yZgxvcX/1YP/Px2MHsTrp9M1EdOPSXeVa7e7k7qU7kk=";
    };
    meta = old.meta // {
      changelog = "https://github.com/ocaml/odoc/blob/${version}/CHANGES.md";
    };
  });

  oidc = callPackage ./oidc { };

  omd = osuper.omd_2.overrideAttrs (_: {
    propagatedBuildInputs = [
      uutf
      uucp
      uunf
      dune-build-info
    ];
  });

  oniguruma = buildDunePackage {
    pname = "oniguruma";
    version = "0.1.2";
    src = builtins.fetchurl {
      url = "https://github.com/alan-j-hu/ocaml-oniguruma/releases/download/0.2.0/oniguruma-0.2.0.tbz";
      sha256 = "1ry5jkvbnmc3k7kl9p7a6pzjjyby9g83krs6scbbwvijmb660di6";
    };
    buildInputs = [ dune-configurator ];
    propagatedBuildInputs = [ oniguruma-lib ];
  };

  parseff =
    if lib.versionAtLeast ocaml.version "5.3" then
      buildDunePackage rec {
        pname = "parseff";
        version = "0.6.1";
        src = fetchurl {
          url = "https://github.com/davesnx/parseff/releases/download/0.6.1/parseff-0.6.1.tbz";
          hash = "sha256-W7K0gnKNgGnulyKgn/0mGmKH1XdFoXWCQ+bjXkFg5xU=";
        };
        propagatedBuildInputs = [
          uucp
        ];
        meta = {
          description = "Direct-style parser combinator library for OCaml 5 with zero-copy spans";
          homepage = "https://github.com/davesnx/parseff";
          license = lib.licenses.mit;
          maintainers = [ ];
        };
      }
    else
      null;

  opam = buildDunePackage {
    inherit (super-opam) src version meta;
    pname = "opam";
    nativeBuildInputs = [ curl-oc ];
    configureFlags = [ "--disable-checks" ];
    propagatedBuildInputs = [
      cmdliner
      opam-client
    ];
  };
  opam-solver = osuper.opam-solver.overrideAttrs (_: {
    propagatedBuildInputs = [
      opam-0install-cudf
      re
      dose3
      opam-format
    ];
  });
  opaline = super-opaline.override {
    buildPackages = buildPackages // {
      buildPackages = {
        ocamlPackages = oself;
      };
    };
  };

  oui = osuper.oui.overrideAttrs (_: {
    buildInputs = [ ppxlib ];
  });

  ocaml-lua = osuper.ocaml-lua.overrideAttrs (_: {
    version = "1.10";
    src = fetchurl {
      url = "https://github.com/pdonadeo/ocaml-lua/archive/refs/tags/v1.10.tar.gz";
      hash = "sha256-xGFp69EoO6jqomL6rXJ7nbNPiiAcR072FNUYkcv4gsc=";
    };
    minimalOCamlVersion = "4.11";
    # Keep using Nixpkgs' Lua instead of the vendored source archive.
    postPatch = ''
      rm -r src/lua_c
      substituteInPlace src/dune \
        --replace-fail '-Ilua_c' "" \
        --replace-fail '(extra_deps lua_c/lua.h lua_c/luaconf.h lua_c/lauxlib.h lua_c/lualib.h)' "" \
        --replace-fail '(libraries unix threads lua_c)' \
          '(libraries unix threads) (c_library_flags -llua)'
    '';
  });

  owl-base = osuper.owl-base.overrideAttrs (_: {
    version = "1.3";
    src = fetchurl {
      url = "https://github.com/owlbarn/owl/releases/download/1.3/owl-1.3.tbz";
      hash = "sha256-ts+HsVsDYyzy+sgunIwWC1smrlXM5aPUqxKNvoLiuKw=";
    };
    minimalOCamlVersion = "4.12";
    meta.platforms = lib.platforms.all;
  });
  owl = osuper.owl.overrideAttrs (_: {
    buildInputs = [
      dune-configurator
      base
    ];
    doCheck = false;
    meta = owl-base.meta;
  });

  # nixpkgs removed these PCRE 1 bindings, which existing packages still need.
  ocaml_pcre = buildDunePackage (finalAttrs: {
    pname = "pcre";
    version = "8.0.5";

    src = fetchurl {
      url = "https://github.com/mmottl/pcre-ocaml/releases/download/${finalAttrs.version}/pcre-${finalAttrs.version}.tbz";
      hash = "sha256-7ZvPiNeBdnrWp8BICv8J1YifL8UA3aDRYgoXhtTkRJA=";
    };

    buildInputs = [ dune-configurator ];
    propagatedBuildInputs = [ pcre-oc ];

    meta = {
      homepage = "https://mmottl.github.io/pcre-ocaml";
      description = "Efficient C-library for pattern matching with Perl-style regular expressions in OCaml";
      license = lib.licenses.lgpl21Plus;
      maintainers = [ ];
    };
  });

  otfed = osuper.otfed.overrideAttrs (o: {
    buildInputs = [
      uutf
      ppxlib
      ppx_deriving
      ppx_inline_test
    ];
    propagatedBuildInputs = [
      base
      stdio
    ];
  });

  patch = osuper.patch.overrideAttrs (_: {
    doCheck = true;
  });

  pg_query = callPackage ./pg_query { };
  pgocaml = osuper.pgocaml.overrideAttrs (o: {
    buildInputs = [
      ppxlib
    ];
    propagatedBuildInputs = [
      calendar
      csv
      hex
      re
      rresult
      sexplib
      camlp-streams
      ppx_deriving
      ppx_sexp_conv
    ];
  });

  pgsolver = osuper.pgsolver.overrideAttrs (_: {
    version = "5.0";
    minimalOCamlVersion = "4.12";
    src = fetchurl {
      url = "https://github.com/tcsprojects/pgsolver/archive/refs/tags/v5.0.tar.gz";
      hash = "sha256-xMLkG5wtO9vLib6CVnzDS2Rqigkwa0GirrPtJxAFhAs=";
    };
    # The release now declares public_names for the installed tools.
    patchPhase = null;
    doCheck = true;
  });

  pgx_eio = if lib.versionAtLeast ocaml.version "5.0" then osuper.pgx_eio else null;

  piaf = if lib.versionAtLeast ocaml.version "5.0" then callPackage ./piaf { } else null;

  plist-xml = buildDunePackage {
    pname = "plist-xml";
    version = "";
    src = builtins.fetchurl {
      url = "https://github.com/alan-j-hu/ocaml-plist-xml/releases/download/0.5.0/plist-xml-0.5.0.tbz";
      sha256 = "1hw3l8q8ip56niszh24yr6dijm7da2rrixdyviffyxv4c9dhd1di";
    };
    nativeBuildInputs = [ menhir ];
    propagatedBuildInputs = [
      menhirLib
      xmlm
      base64
      cstruct
      iso8601
    ];
  };

  postgresql = osuper.postgresql.overrideAttrs (o: {
    src =
      if lib.versionAtLeast ocaml.version "5.0" then
        builtins.fetchurl {
          url = "https://github.com/mmottl/postgresql-ocaml/releases/download/5.4.0/postgresql-5.4.0.tbz";
          sha256 = "1h66bw2faln2bdssaawsxjbfk7k9kh0gd7m0dd5a19h9kfz4hhnf";
        }
      else
        o.src;

    postPatch = ''
      substituteInPlace lib/dune --replace-fail " bigarray" ""
    '';
  });

  ppx_cstruct = disableTests osuper.ppx_cstruct;

  ppx_cstubs = buildDunePackage {
    pname = "ppx_cstubs";
    version = "0.7.0";
    minimalOCamlVersion = "4.08";

    src = fetchFromGitHub {
      owner = "fdopen";
      repo = "ppx_cstubs";
      rev = "0.7.0";
      hash = "sha256-qMmwRWCIfNyhCQYPKLiufnb57sTR3P+WInOqtPDywFs=";
    };

    # patches = [ ./ppxlib.patch ];
    postPatch = ''
      substituteInPlace src/internal/std.mli \
        --replace-fail 'CCResult.result' 'CCResult.t'

      substituteInPlace src/internal/ppxc__script_real.ml \
      --replace 'C_content_make ()' 'C_content_make (struct end)'

      ${lib.optionalString (lib.versionOlder "5.2" ocaml.version) ''
        substituteInPlace src/custom/ppx_cstubs_custom.cppo.ml \
        --replace-fail "init_code fun_code" "init_code" \
        --replace-fail "can_free = fun_code = []" "can_free = fun_code"
      ''}
    '';

    nativeBuildInputs = [ cppo ];

    buildInputs = [
      bigarray-compat
      containers
      findlib
      integers
      num
      ppxlib
      re
    ];

    propagatedBuildInputs = [ ctypes ];

    meta = with lib; {
      homepage = "https://github.com/fdopen/ppx_cstubs";
      description = "Preprocessor for easier stub generation with ocaml-ctypes";
      license = licenses.lgpl21Plus;
      maintainers = [ lib.maintainers.anmonteiro ];
    };
  };

  ppx_jsx_embed = callPackage ./ppx_jsx_embed { };

  ppx_import = (osuper.ppx_import.override { version = "1.13.0"; }).overrideAttrs (_: {
    buildInputs = [ ppxlib ];
    propagatedBuildInputs = [ ];
  });

  ppx_make = buildDunePackage {
    pname = "ppx_make";
    version = "0.4.0";
    src = fetchurl {
      url = "https://github.com/bn-d/ppx_make/archive/refs/tags/v0.4.0.tar.gz";
      hash = "sha256-enLUhI9SC6xRuDdmEQHL0mvI30IFjKLRk3bJeSXxDCE=";
    };
    propagatedBuildInputs = [ ppxlib ];
    doCheck = true;
    # Newer ppxlib versions print nested functions differently. Derive
    # the implementation directly and still check it against the interface.
    postPatch = lib.optionalString (lib.versionAtLeast ppxlib.version "0.36") ''
      sed -i '/^\[@@deriving_inline make\]/,/^\[@@@end\]/c\[@@deriving make]' test/variant_types.ml
    '';
    checkInputs = [
      ounit2
      ppx_show
    ];
    meta = {
      description = "PPX deriver for generating make functions";
      homepage = "https://github.com/bn-d/ppx_make";
      license = lib.licenses.mit;
    };
  };

  ppx_optint = buildDunePackage {
    pname = "ppx_optint";
    version = "0.2.0";
    src = builtins.fetchurl {
      url = "https://github.com/reynir/ppx_optint/releases/download/v0.2.0/ppx_optint-0.2.0.tbz";
      sha256 = "09casz0hzmhj8ajjq595a8aa1l567lzhiszjrv2d8q0jbr8zw19l";
    };
    propagatedBuildInputs = [
      optint
      ppxlib
    ];
  };

  ppx_rapper = callPackage ./ppx_rapper { };
  ppx_rapper_async = callPackage ./ppx_rapper/async.nix { };
  ppx_rapper_lwt = callPackage ./ppx_rapper/lwt.nix { };

  ppx_deriving =
    if lib.versionAtLeast ocaml.version "5.3" then
      osuper.ppx_deriving.overrideAttrs (_: {
        buildInputs = [ ppxlib ];
        propagatedBuildInputs = [
          findlib
          ppx_derivers
        ];
      })
    else
      osuper.ppx_deriving;

  ppx_deriving_cmdliner = osuper.ppx_deriving_cmdliner.overrideAttrs (o: {
    patches = o.patches ++ [ ./ppx_deriving_cmdliner.patch ];
    buildInputs = [ ppxlib ];
    postPatch = ''
      substituteInPlace src/dune --replace-fail "runtime result" "runtime"
      substituteInPlace test/dune --replace-fail "alcotest result" "alcotest"
    '';
    propagatedBuildInputs = [
      cmdliner_1
      ppx_deriving
      result
    ];
  });

  ppx_deriving_hash = osuper.ppx_deriving_hash.overrideAttrs (
    old:
    lib.optionalAttrs (old.version == "0.1.2") {
      # Backport recursive hashing fixes from 0.1.5 for ppxlib < 0.36.
      patches = (old.patches or [ ]) ++ [ ./ppx_deriving_hash-recursive-alias.patch ];
    }
  );

  ppx_deriving_yaml = osuper.ppx_deriving_yaml.overrideAttrs (o: {
    doCheck = false;
    postPatch = (o.postPatch or "") + ''
      substituteInPlace src/yaml/dune \
        --replace-fail \
          $'(mdx\n (files index.mld)\n (package ppx_deriving_yaml)\n (libraries ppxlib ppx_deriving_yaml yaml))' \
          $'(mdx\n (files index.mld)\n (package ppx_deriving_yaml)\n (deps (package ppx_deriving_yaml))\n (libraries ppxlib ppx_deriving_yaml yaml))'
    '';
  });

  ppx_deriving_jsonschema = buildDunePackage {
    pname = "ppx_deriving_jsonschema";
    version = "0.0.1";
    src = builtins.fetchurl {
      url = "https://github.com/ahrefs/ppx_deriving_jsonschema/releases/download/0.0.1/ppx_deriving_jsonschema-0.0.1.tbz";
      sha256 = "19l5jvk6w3v6jqik13826nsc62yd3ahni80gb94ipcp8056hivsk";
    };
    propagatedBuildInputs = [ ppxlib ];
  };

  ppx_deriving_yojson =
    if lib.versionAtLeast ocaml.version "5.3" then
      osuper.ppx_deriving_yojson.overrideAttrs (o: {
        src = fetchFromGitHub {
          owner = "ocaml-ppx";
          repo = "ppx_deriving_yojson";
          rev = "1a4b06d2045ed91f30d72cdd8cce7d002c3c2503";
          hash = "sha256-94qdFL6mvbBCs9d/mEAlC3TbKAHZTakPvJn9DRzogdc=";
        };
        patches = [ ];
        doCheck = false;
        buildInputs = [ ppxlib ];
        propagatedBuildInputs = [
          ppx_deriving
          yojson
        ];
      })
    else
      osuper.ppx_deriving_yojson;

  ppx_repr = disableTests osuper.ppx_repr;

  ppx_show = osuper.ppx_show.overrideAttrs (old: {
    # OCaml 5.3 and later reject an empty explicit list of quantified variables.
    postPatch = lib.optionalString (lib.versionAtLeast ocaml.version "5.3") ''
      substituteInPlace src/ppx_show.ml \
        --replace-fail 'let constraint_ =' \
          'let constraint_ = if td.ptype_params = [] then type_of_type_decl td else'
    '';
    # Consumers of the rewriter also need ppxlib and stdcompat.
    propagatedBuildInputs = old.buildInputs;
    buildInputs = [ ];
    src = fetchFromGitHub {
      owner = "anmonteiro";
      repo = "ppx_show";
      rev = "fc4030fd613d95fc9776a2757dc18544923ac190";
      hash = "sha256-1LRLXv5NNkgwMDdNEiV1dheZJDR6WiyclCeW9sUdpQc=";
    };
  });

  ppx_tools = if lib.versionOlder "5.2" ocaml.version then null else osuper.ppx_tools;

  ppxlib_gt_0_37 = osuper.ppxlib.overrideAttrs (_: {
    version = "0.39.0";
    name = "ocaml${ocaml.version}-ppxlib-0.39.0";
    src = fetchFromGitHub {
      owner = "ocaml-ppx";
      repo = "ppxlib";
      tag = "0.39.0";
      hash = "sha256-G61N6fSW4g+urotTzt3qjb+opA9K9q6HjbzI8XlzyWI=";
    };

    propagatedBuildInputs = [
      ocaml-compiler-libs
      ppx_derivers
      sexplib0
      stdlib-shims
    ];
  });

  ppxlib =
    if lib.versionAtLeast ocaml.version "5.3" then
      ppxlib_gt_0_37
    else
      osuper.ppxlib.overrideAttrs (_: {
        version = "0.35.0";
        name = "ocaml${ocaml.version}-ppxlib-0.35.0";
        src = builtins.fetchurl {
          url = "https://github.com/ocaml-ppx/ppxlib/releases/download/0.35.0/ppxlib-0.35.0.tbz";
          sha256 = "09dr5n1j2pf6rbssfqbba32jzacq31sdr12nwj3h89l4kzy5knfr";
        };
      });

  ppxlib-tools = buildDunePackage {
    pname = "ppxlib-tools";
    inherit (ppxlib) version src;
    propagatedBuildInputs = [
      ppxlib
      cmdliner
      yojson
    ];
  };

  processor = buildDunePackage {
    version = "0.2";
    pname = "processor";
    src = fetchFromGitHub {
      owner = "haesbaert";
      repo = "ocaml-processor";
      rev = "0.2";
      hash = "sha256-0jxi3Qz1nlnClPQ6Za0vFBig4ahrkyezicyqmErx1QE=";
    };
  };

  prometheus = osuper.prometheus.overrideAttrs (_: {
    version = "2.0";
    src = fetchurl {
      url = "https://github.com/mirage/prometheus/releases/download/v2.0/prometheus-2.0.tbz";
      hash = "sha256-lMtelWBtX/F7TRGAHq0eoZgcBrF7CElQ16Aykz2ZGoM=";
    };
    minimalOCamlVersion = "4.11";
    propagatedBuildInputs = [ re ];
  });
  prometheus-lwt = callPackage ./prometheus/lwt.nix { };
  prometheus-reporter = callPackage ./prometheus/reporter.nix { };
  prometheus-app = osuper.prometheus-app.overrideAttrs (old: {
    propagatedBuildInputs = old.propagatedBuildInputs ++ [
      prometheus-lwt
      prometheus-reporter
      uri
    ];
  });

  pyml = disableTests osuper.pyml;

  qrc =
    let
      version = "0.2.0";
    in
    stdenv.mkDerivation {
      name = "ocaml${ocaml.version}-qrc-${version}";
      inherit version;
      src = builtins.fetchurl {
        url = "https://erratique.ch/software/qrc/releases/qrc-0.2.0.tbz";
        sha256 = "04cs8h26d9g3n07rb01jgzz2w51y9skvr03488fwchq7y95kk49w";
      };

      nativeBuildInputs = [
        ocaml
        findlib
        ocamlbuild
      ];
      buildInputs = [ topkg ];
      propagatedBuildInputs = [ cmdliner ];

      strictDeps = true;
      buildPhase = topkg.buildPhase + " --with-cmdliner true";

      inherit (topkg) installPhase;
    };

  rawlink = buildDunePackage {
    pname = "rawlink";
    version = "2.1";
    minimalOCamlVersion = "4.09";
    src = fetchurl {
      url = "https://github.com/haesbaert/rawlink/releases/download/v2.1/rawlink-2.1.tbz";
      hash = "sha256-BGuUUOcbsT8tRO/NSeXOdYUNOL8r9T2p5i/ZalGzhs4=";
    };
    buildInputs = [ ppx_cstruct ];
    propagatedBuildInputs = [ cstruct ];
    meta = {
      description = "Portable library for raw link-layer packets";
      homepage = "https://github.com/haesbaert/rawlink";
      license = lib.licenses.isc;
      platforms = lib.platforms.unix;
    };
  };

  rawlink-lwt = buildDunePackage {
    pname = "rawlink-lwt";
    inherit (rawlink) version src;
    propagatedBuildInputs = [
      lwt
      rawlink
    ];
    meta = rawlink.meta // {
      description = "Lwt bindings for Rawlink";
    };
  };

  reanalyze = osuper.reanalyze.overrideAttrs (o: {
    version = "2.27.0";
    src = fetchFromGitHub {
      owner = "rescript-lang";
      repo = "reanalyze";
      tag = "v2.27.0";
      hash = "sha256-dRCVkRQQYPiIbL161+fvyfAg2CTusC3sPbZwXeVRFBE=";
    };
    minimalOCamlVersion = "4.14";
    meta = o.meta // {
      broken = lib.versionAtLeast ocaml.version "5.6";
    };
  });

  reason = osuper.reason.overrideAttrs (o: {
    version = "3.18.0";
    name = "ocaml${ocaml.version}-reason-3.18.0";
    src = fetchFromGitHub {
      owner = "reasonml";
      repo = "reason";
      rev = "02024f3641892afa2fd26a10e4ad9bf74904cb71";
      hash = "sha256-LNAjDsdyg23arWZ5cqfD0ulP7CroyvklKKjo+GPxESE=";
    };
    buildInputs = o.buildInputs ++ [ ppxlib_gt_0_37 ];
    propagatedBuildInputs = [
      dune-build-info
      cmdliner
      menhirLib
    ];

    patches = [ ./0001-rename-labels-ppxlib-0.36.patch ];
    meta.mainProgram = "refmt";
  });

  reason-to-mlx = callPackage ./reason-to-mlx {
    # The converter needs the released parser without JavaScript label renaming.
    reason = reason.overrideAttrs (o: {
      src = fetchFromGitHub {
        owner = "reasonml";
        repo = "reason";
        tag = "3.18.0";
        hash = "sha256-V/5f9EKPN5DQEtFWrhEAkb1HdYg49QYn1o13zdwpa4g=";
      };
      patches = [ ];
      meta = o.meta // {
        broken = lib.versionAtLeast ocaml.version "5.6";
      };
    });
  };

  rtop = osuper.rtop.overrideAttrs (o: {
    buildInputs = (o.buildInputs or [ ]) ++ [ ppxlib_gt_0_37 ];
  });

  raygui = osuper.raygui.overrideAttrs (_: {
    inherit (raylib)
      version
      src
      buildInputs
      ;
  });

  raylib = osuper.raylib.overrideAttrs (old: {
    version = "2.4.2";
    src = fetchurl {
      url = "https://github.com/tjammer/raylib-ocaml/releases/download/2.4.2/raylib-2.4.2.tbz";
      hash = "sha256-mYNdZtzi5tc2k7GveExrdMk3w0iQTRZsJQ3Bthi4H/Q=";
    };
    patches = [ ];
    propagatedBuildInputs =
      if stdenv.hostPlatform.isDarwin then
        [
          ctypes
          integers
        ]
      else
        old.propagatedBuildInputs;
    meta = old.meta // {
      description = "OCaml bindings for Raylib";
    };
  });

  react = osuper.react.overrideAttrs (o: {
    nativeBuildInputs = o.nativeBuildInputs ++ [ topkg ];
  });

  redemon = callPackage ./redemon { };
  redis-sync = callPackage ./redis/sync.nix { };

  rfc7748 = osuper.rfc7748.overrideAttrs (o: {
    patches = [ ];
    src = fetchFromGitHub {
      owner = "burgerdev";
      repo = "ocaml-rfc7748";
      rev = "ed034213ff02cd55870ae1387e91deebc9838eb4";
      hash = "sha256-26w6YcjBgfe2Fz/Z0RvCdU0MR4MAxIk2HGQ0ri0rrqU=";
    };
    checkInputs = o.checkInputs ++ [ hex ];
  });

  ppx_subliner = buildDunePackage {
    pname = "ppx_subliner";
    version = "0.3.0";
    src = fetchurl {
      url = "https://github.com/bn-d/ppx_subliner/archive/refs/tags/v0.3.0.tar.gz";
      hash = "sha256-4bek/EMoaZpf09qyPh8G3pqAjvn8IpT2j0IUlFi5qKw=";
    };
    minimalOCamlVersion = "4.08";
    buildInputs = [ ppx_make ];
    propagatedBuildInputs = [
      cmdliner
      ppxlib
    ];
    doCheck = true;
    checkInputs = [
      alcotest
      ppx_show
      result
    ];
    # ppx_deriving_cmdliner requires Cmdliner 1 and ppxlib < 0.36.
    # Derive the group test's positional argument with subliner on Cmdliner 2.
    preCheck = ''
      substituteInPlace test/dune --replace-fail 'ppx_subliner ppx_deriving_cmdliner' 'ppx_subliner'
      substituteInPlace test/test_group_cmd.{ml,mli} --replace-fail '[@@deriving cmdliner]' '[@@deriving subliner]'
    '';
    meta = {
      description = "Derive Cmdliner commands and subcommands from OCaml types";
      homepage = "https://github.com/bn-d/ppx_subliner";
      license = lib.licenses.mit;
    };
  };

  ppx_deriving_rpc = osuper.ppx_deriving_rpc.overrideAttrs (o: {
    postPatch =
      (o.postPatch or "")
      + lib.optionalString (lib.versionAtLeast ppxlib.version "0.36") ''
        substituteInPlace ppx/dune \
          --replace-fail '(< %{version:ppxlib} 0.36)' 'false' \
          --replace-fail '(>= %{version:ppxlib} 0.36)' 'true'
      '';
  });

  rock = osuper.rock.overrideAttrs (_: {
    src = fetchFromGitHub {
      owner = "ulrikstrid";
      repo = "opium";
      rev = "830f02fb5462619314153cbe7cedf25e49468648";
      sha256 = "sha256-nvSoLvgrlh/wc5IBN5ZHY/onjXFUFcIs+grQslhwe2w=";
    };
  });
  opium = osuper.opium.overrideAttrs (_: {
    patches = [ ./opium-status.patch ];
  });

  rope = osuper.rope.overrideAttrs (_: {
    patches = [ ];
    buildInputs = [ ];
    propagatedBuildInputs = [ benchmark ];
    postPatch = ''
      substituteInPlace "src/dune" --replace-fail "bytes" ""
    '';
  });

  multicore-magic = disableTests osuper.multicore-magic;

  saturn = osuper.saturn.overrideAttrs (o: {
    patches = (o.patches or [ ]) ++ [ ./saturn-ws-deque-ordering.patch ];
  });

  sedlex = (osuper.sedlex.override { inherit ppxlib; }).overrideAttrs (_: {
    doCheck = false;
  });

  sendfile = callPackage ./sendfile { };

  samplerate = osuper.samplerate.overrideAttrs (old: {
    version = "0.1.7";
    src = fetchurl {
      url = "https://github.com/savonet/ocaml-samplerate/archive/refs/tags/v0.1.7.tar.gz";
      hash = "sha256-JsRqJNFyNUUPrAko4HmBMAjRBfiJyyvMBgeYA6PDZgk=";
    };
    minimalOCamlVersion = "4.14";
    nativeBuildInputs = old.nativeBuildInputs ++ [ pkg-config ];
  });

  sherlodoc = callPackage ./sherlodoc { };

  sodium = buildDunePackage {
    pname = "sodium";
    version = "0.8+ahrefs";
    src = fetchFromGitHub {
      owner = "ahrefs";
      repo = "ocaml-sodium";
      rev = "4c92a94a330f969bf4db7fb0ea07602d80c03b14";
      sha256 = "sha256-FRM8F4ID2GOs93Fmt8RLMiz4zbkVTsgqa9Gse6tYvVQ=";
    };
    patches = [ ./sodium-cc-patch.patch ];
    postPatch = ''
      substituteInPlace lib_gen/dune --replace-fail "ctypes)" "ctypes ctypes.stubs)"
      substituteInPlace lib_gen/dune --replace-fail "ctypes s" "ctypes ctypes.stubs s"
      substituteInPlace lib_gen/dune --replace-fail \
        "ocamlfind query ctypes ctypes.stubs" \
        "ocamlfind query ctypes"
    '';
    propagatedBuildInputs = [
      ctypes
      libsodium
    ];
  };

  soundtouch = osuper.soundtouch.overrideAttrs (o: {
    NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isDarwin "-I${lib.getDev libcxx}/include/c++/v1";
  });

  sourcemaps = buildDunePackage {
    pname = "sourcemaps";
    version = "n/a";
    src = fetchFromGitHub {
      owner = "flow";
      repo = "ocaml-sourcemaps";
      rev = "2bc7e6e";
      sha256 = "sha256-eyiK3bhUMswW9cwlKrSTErwseOp/Qn2rKcw4T5DtuOo=";
    };
    propagatedBuildInputs = [ vlq ];
  };

  ssl = (osuper.ssl.override { openssl = openssl-oc.dev; }).overrideAttrs (_: {
    nativeCheckInputs = [ openssl-oc.bin ];
  });

  stdcompat = buildDunePackage {
    pname = "stdcompat";
    version = "21";

    src = fetchFromGitHub {
      owner = "anmonteiro";
      repo = "stdcompat";
      rev = "ab4b9c7c1475bc249d8dacf973d9b2eaebe0ebd1";
      hash = "sha256-PEevW2K5Y7Uv8IJ6oAxJNPVXRdQZPXjOzDHqhfRMJOM=";
    };

    dontConfigure = true;

    meta = {
      homepage = "https://github.com/thierry-martinez/stdcompat";
      license = lib.licenses.bsd2;
      maintainers = [ lib.maintainers.anmonteiro ];
    };
  };

  subscriptions-transport-ws = callPackage ./subscriptions-transport-ws { };

  synchronizer = if lib.versionOlder "5.2" ocaml.version then osuper.synchronizer else null;

  syndic = buildDunePackage (finalAttrs: {
    pname = "syndic";
    version = "1.8.0";
    src = builtins.fetchurl {
      url = "https://github.com/Cumulus/${finalAttrs.pname}/releases/download/v${finalAttrs.version}/syndic-${finalAttrs.version}.tbz";
      sha256 = "1981j7jpjji7614282r74w62s7fyrm32a10mccq5j3dr23rp7871";
    };
    propagatedBuildInputs = [
      xmlm
      uri
      ptime
    ];
  });

  tally = callPackage ./tally { };

  taglib = osuper.taglib.overrideAttrs (o: {
    NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isDarwin "-I${lib.getDev libcxx}/include/c++/v1";
  });

  tar-mirage = buildDunePackage {
    pname = "tar-mirage";
    inherit (tar) version src;
    propagatedBuildInputs = [
      lwt
      mirage-block
      mirage-clock
      mirage-kv
      ptime
      mirage-ptime
      tar
    ];
  };

  tcpip = (disableTests osuper.tcpip).overrideAttrs (_: {
    version = "9.0.2";
    src = fetchurl {
      url = "https://github.com/mirage/mirage-tcpip/releases/download/v9.0.2/tcpip-9.0.2.tbz";
      hash = "sha256-bteI5etaVzXmdNPJaQmWFi8op2Zfm2nlCcODvQr7cMc=";
    };
  });

  testo = osuper.testo.overrideAttrs (o: {
    buildInputs = [ ppxlib ];
  });
  testo-diff = osuper.testo-diff.overrideAttrs (o: {
    buildInputs = [ ppxlib ];
  });
  testo-util = osuper.testo-util.overrideAttrs (o: {
    buildInputs = [ ppxlib ];
  });
  textmate-language = buildDunePackage {
    pname = "textmate-language";
    version = "0.6.0";
    src = builtins.fetchurl {
      url = "https://github.com/alan-j-hu/ocaml-textmate-language/releases/download/0.6.0/textmate-language-0.6.0.tbz";
      sha256 = "00pv9g2did3lymkyjws6m902fdk9985hf93sghpxvnj4my405wdn";
    };
    propagatedBuildInputs = [ oniguruma ];
  };

  timedesc = osuper.timedesc.overrideAttrs (_: {
    doCheck = true;
    checkPhase = ''
      runHook preCheck
      dune runtest -p timedesc timedesc-sexp
      runHook postCheck
    '';
    checkInputs = [
      crowbar
      alcotest
      qcheck-alcotest
      qcheck
    ];
  });
  timedesc-json = callPackage ./timere/timedesc-json.nix { };
  timedesc-sexp = callPackage ./timere/timedesc-sexp.nix { };
  timere = callPackage ./timere/default.nix { };
  timere-parse = callPackage ./timere/parse.nix { };

  tls-eio = if lib.versionAtLeast ocaml.version "5.0" then osuper.tls-eio else null;

  torch = osuper.torch.overrideAttrs (o: {
    src = fetchFromGitHub {
      owner = "janestreet";
      repo = "torch";
      rev = "v0.17.1";
      hash = "sha256-+oQ1nnDNPTFdUSuOpOihcpZewfUjbMrcQ1tVuj+YLsM=";
    };
    patches = [ ];
    # postPatch = ''
    # substituteInPlace src/wrapper/dune --replace-fail "ctypes.foreign" "ctypes-foreign"
    # '';
    NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isDarwin "-I${lib.getDev libcxx}/include/c++/v1";
    propagatedBuildInputs = [
      ppx_jane
      ppx_string
      ctypes
      core_unix
      ctypes-foreign
    ];
    # o.propagatedBuildInputs ++
    # [  ] ++
    # lib.optionals stdenv.hostPlatform.isDarwin [ darwin.apple_sdk.frameworks.Accelerate ];
    doCheck = !stdenv.hostPlatform.isDarwin;
    checkPhase = "dune runtest --profile=release";
  });

  trace = osuper.trace.overrideAttrs (_: {
    propagatedBuildInputs = [ mtime ];
  });
  trace-fuchsia = buildDunePackage {
    pname = "trace-fuchsia";
    inherit (trace) version src;
    propagatedBuildInputs = [
      trace
      mtime
    ];
  };

  tsdl = osuper.tsdl.overrideAttrs (_: {
    version = "1.3.0";
    src = fetchurl {
      url = "https://erratique.ch/software/tsdl/releases/tsdl-1.3.0.tbz";
      hash = "sha256-2MW+mc3fDgzx1zxIb6kkow+A370M60lgyJJ7z6Wxq2o=";
    };
  });

  tsdl-ttf = osuper.tsdl-ttf.overrideAttrs (_: {
    version = "0.7";
    src = fetchurl {
      url = "https://github.com/sanette/tsdl-ttf/archive/refs/tags/0.7.tar.gz";
      hash = "sha256-gWz9yyNDKL10IwXGF3d6qIw4+SS7yto3Mqgex2JLddM=";
    };
  });

  # TyXML 5 needs ppxlib >= 0.36, including on older OCaml versions.
  tyxml-jsx = callPackage ./tyxml/jsx.nix { ppxlib = ppxlib_gt_0_37; };
  tyxml-lwd = if lib.versionOlder tyxml.version "5.0" then osuper.tyxml-lwd else null;
  tyxml-ppx = callPackage ./tyxml/ppx.nix { ppxlib = ppxlib_gt_0_37; };
  tyxml-syntax = callPackage ./tyxml/syntax.nix { ppxlib = ppxlib_gt_0_37; };

  unisim_archisec = osuper.unisim_archisec.overrideAttrs (_: {
    version = "0.0.14";
    src = fetchurl {
      url = "https://github.com/binsec/unisim_archisec/releases/download/0.0.14/unisim_archisec-0.0.14.tbz";
      hash = "sha256-Rhi/V52lAGSksDmItcxdB5bt5nF/duR+GSirJCfZqwQ=";
    };
  });

  unix-errno = osuper.unix-errno.overrideAttrs (_: {
    src = fetchFromGitHub {
      owner = "xapi-project";
      repo = "ocaml-unix-errno";
      rev = "a36eec0aa612141ababbc8131a489bc6df7094a8";
      hash = "sha256-8e5NR69LyHnNdbDA/18OOYCUtsJW0h3mZkgxiQ85/QI=";
    };
    propagatedBuildInputs = [
      ctypes
      integers
    ];
  });

  uring = osuper.uring.overrideAttrs (
    _:
    {
      postPatch = ''
        patchShebangs vendor/liburing/configure
        substituteInPlace lib/uring/dune --replace-fail \
          '(run ./configure)' '(bash "./configure")'
      '';
    }
    //
      lib.optionalAttrs (lib.versionAtLeast ocaml.version "5.1" && lib.versionOlder ocaml.version "5.2")
        {
          version = "2.7.0";
          src = builtins.fetchurl {
            url = "https://github.com/ocaml-multicore/ocaml-uring/releases/download/v2.7.0/uring-2.7.0.tbz";
            sha256 = "sha256-mePi6/TXtxgtLYLyHRAdnRcgeldCVgUaPY+MZXSzC6U=";
          };
        }
    # Eio 1.6 on OCaml 5.2 and 5.3 still needs APIs removed in uring 2.15.2.
    //
      lib.optionalAttrs (lib.versionAtLeast ocaml.version "5.2" && lib.versionOlder ocaml.version "5.4")
        {
          version = "2.15.1";
          src = builtins.fetchurl {
            url = "https://github.com/ocaml-multicore/ocaml-uring/releases/download/v2.15.1/uring-2.15.1.tbz";
            sha256 = "sha256-j7ivQPKDbOIqjycknQsSI+eQjrAv3U66tWmEIUTdwLE=";
          };
        }
  );

  uspf = buildDunePackage {
    pname = "uspf";
    version = "0.2.2";
    src = fetchurl {
      url = "https://github.com/mirage/uspf/releases/download/0.2.2/uspf-0.2.2.tbz";
      hash = "sha256-nwJrdZ7q3pAF5JqCRdnmQWM3xTkQ1wf5Q7IC1+pHNhE=";
    };
    propagatedBuildInputs = [
      logs
      colombe
      mrmime
      ipaddr
      hmap
      angstrom
      domain-name
      dns
      dns-client
      fmt
      lwt
    ];
    doCheck = true;
    checkInputs = [
      alcotest
      rresult
    ];
  };

  uspf-lwt = buildDunePackage {
    pname = "uspf-lwt";
    inherit (uspf) version src;
    propagatedBuildInputs = [
      uspf
      lwt
      dns-client-lwt
    ];
  };

  uspf-mirage = buildDunePackage {
    pname = "uspf-mirage";
    inherit (uspf) version src;
    propagatedBuildInputs = [
      uspf
      dns-client-mirage
    ];
  };

  # The Unix library is now installed as uspf.unix by the main package.
  uspf-unix = uspf;

  # Tally requires OCaml 5.5 and is unavailable on Windows.
  utcp = osuper.utcp.overrideAttrs (
    old:
    lib.optionalAttrs (lib.versionAtLeast ocaml.version "5.5" && !stdenv.hostPlatform.isWindows) {
      version = "0.0.11";
      src = fetchurl {
        url = "https://git.robur.coop/robur/utcp/releases/download/v0.0.11/utcp-0.0.11.tbz";
        hash = "sha256-Rz5EDxd3kl/f5x9k1W4p5sNQDtPoT/euEhf8IVD5lUs=";
      };
      minimalOCamlVersion = "5.5";
      propagatedBuildInputs = lib.subtractLists [ metrics ] old.propagatedBuildInputs ++ [ tally ];
      meta = old.meta // {
        license = lib.licenses.agpl3Plus;
      };
    }
  );

  utop = osuper.utop.overrideAttrs (
    _:
    {
      version = "2.18.0-1";
      src = fetchurl {
        url = "https://github.com/ocaml-community/utop/releases/download/2.18.0/utop-2.18.0-1.tar.gz";
        hash = "sha256-OM8h8ziOUUmfSBzl4etu+2BjLAnLbIfT8TIGeB1O428=";
      };
      dontGzipMan = true;
      doCheck = true;
      checkInputs = [ alcotest ];
    }
    //
      lib.optionalAttrs
        (stdenv.cc.isGNU && lib.versionAtLeast ocaml.version "5.0" && lib.versionOlder ocaml.version "5.1")
        {
          # OCaml 5.0 emits old-style C declarations that conflict under GCC 15's C23 default.
          NIX_CFLAGS_COMPILE = "-std=gnu17";
        }
  );

  vg = (osuper.vg.override { htmlcBackend = false; }).overrideAttrs (_: {
    propagatedBuildInputs = [
      uchar
      gg
      uutf
      otfm
    ];
  });

  visitors = osuper.visitors.overrideAttrs (
    o:
    {
      buildInputs = [ ppxlib ];
      propagatedBuildInputs = [ ppx_deriving ];
      postPatch = ''
        substituteInPlace runtime/dune --replace-fail '(libraries result)' ""
        substituteInPlace src/dune --replace-fail '(libraries result' "(libraries "
      '';
    }
    // lib.optionalAttrs (lib.versionAtLeast ppxlib.version "0.37") {
      version = "20260520";
      src = fetchurl {
        url = "https://gitlab.inria.fr/fpottier/visitors/-/archive/20260520/archive.tar.gz";
        hash = "sha256-dRgxabNQPxsvmcYaVCo1nM2jTbk2VRTPkiKu4XsPVfo=";
      };
      minimalOCamlVersion = "4.14.2";
    }
  );

  vlq = osuper.vlq.overrideAttrs (old: {
    propagatedBuildInputs = [ camlp-streams ];
    postPatch = ''
      substituteInPlace "src/dune" --replace-fail \
        '(public_name vlq))' '(libraries camlp-streams)(public_name vlq))'
    '';
    meta = old.meta // {
      broken = false;
    };
  });

  websocket = buildDunePackage {
    pname = "websocket";
    version = "2.18";
    src = builtins.fetchurl {
      url = "https://github.com/vbmithr/ocaml-websocket/releases/download/2.18/websocket-2.18.tbz";
      sha256 = "sha256-02mUp83Gk+rgTYCgn0fj5CSCvfsVduDZJaiWx5YboJY=";
    };
    propagatedBuildInputs = [
      cohttp
      astring
      base64
      ocplib-endian
      mirage-crypto-rng
    ];
  };
  websocket-lwt-unix = buildDunePackage {
    pname = "websocket-lwt-unix";
    inherit (websocket) src version;
    propagatedBuildInputs = [
      logs
      lwt
      websocket
      conduit-lwt-unix
      cohttp-lwt-unix
      mirage-crypto-rng
      sexplib
    ];
    doCheck = true;
  };

  httpun-ws = callPackage ./httpun-ws { };
  httpun-ws-lwt = callPackage ./httpun-ws/lwt.nix { };
  httpun-ws-lwt-unix = callPackage ./httpun-ws/lwt-unix.nix { };
  httpun-ws-async = callPackage ./httpun-ws/async.nix { };
  httpun-ws-mirage = callPackage ./httpun-ws/mirage.nix { };

  phylogenetics = osuper.phylogenetics.overrideAttrs (o: {
    buildInputs = (o.buildInputs or [ ]) ++ [
      ppxlib
      ppx_deriving
      ppx_inline_test
    ];
    propagatedBuildInputs = o.propagatedBuildInputs ++ [ yojson ];
  });

  webauthn = buildDunePackage {
    pname = "webauthn";
    version = "0.2.0";
    src = fetchFromGitHub {
      owner = "robur-coop";
      repo = "webauthn";
      rev = "ea5fc357da2d6bf1f1a35cc89af26d281f5c6521";
      hash = "sha256-85Aoep+/qxr3qkRIte5QgyitvzDdGsPG4kR3xa0Gq4E=";
    };
    buildInputs = [ ppxlib ];
    propagatedBuildInputs = [
      ppx_deriving_yojson
      cbor
      mirage-crypto-rng
      mirage-crypto-ec
      base64
      x509
    ];
  };

  xtmpl = osuper.xtmpl.overrideAttrs (_: {
    version = "1.2.0";
    src = fetchurl {
      url = "https://www.good-eris.net/xtmpl/releases/xtmpl-1.2.0.tar.bz2";
      hash = "sha256-chQPpFg6o2mtBW3bqNmSnM1mk9lv0obWkeIzM+/AkNk=";
    };
    minimalOCamlVersion = "4.12";
  });

  xtmpl_ppx = osuper.xtmpl_ppx.overrideAttrs (_: {
    # Xtmpl 1.2.0 includes the ppxlib compatibility fix.
    postPatch = "";
  });

  xxhash = osuper.xxhash.overrideAttrs (_: {
    postPatch = ''
      substituteInPlace lib/dune --replace-fail "ctypes.foreign" ""
      substituteInPlace stubs/dune --replace-fail "ctypes.foreign" ""
      substituteInPlace stubs/dune --replace-fail "libraries ctypes)" "libraries ctypes ctypes.stubs)"
    '';
  });

  yamlx = osuper.yamlx.overrideAttrs (o: {
    buildInputs = [ ppxlib ];
  });

  yuscii = disableTests osuper.yuscii;

  zarith = (osuper.zarith.override { gmp = gmp-oc; });

  zed = osuper.zed.overrideAttrs (o: {
    propagatedBuildInputs = [
      react
      uchar
      uutf
      uucp
      uuseg
    ];
    postPatch = ''
      substituteInPlace src/dune --replace-fail "result" ""
    '';
  });

  syto = buildDunePackage {
    pname = "syto";
    version = "0.2.0";
    src = fetchurl {
      url = "https://codeberg.org/duras/syto/releases/download/0.2.0/syto-0.2.0.tar.gz";
      hash = "sha256-1sYiMuA58gJIyg1SYvp6zLjGIzMF3pTuMQzYEEpFPRg=";
    };
    minimalOCamlVersion = "4.14";
    doCheck = true;
    checkInputs = [
      alcotest
      mdx
    ];
    nativeCheckInputs = [ mdx ];
    meta = {
      description = "POSIX filename and path pattern matching";
      homepage = "https://codeberg.org/duras/syto";
      license = lib.licenses.isc;
    };
  };

  tbls = buildDunePackage {
    pname = "tbls";
    version = "0.5.0";
    src = fetchurl {
      url = "https://codeberg.org/duras/tbls/releases/download/0.5.0/tbls-0.5.0.tar.gz";
      hash = "sha256-gjYRIPApyEt/D41p9j3NKq5atyxukiIOb6rOJNRdn7E=";
    };
    minimalOCamlVersion = "4.14";
    doCheck = true;
    checkInputs = [
      alcotest
      mdx
      uucp
    ];
    nativeCheckInputs = [ mdx ];
    meta = {
      description = "Render tables as plain text, Markdown or HTML";
      homepage = "https://codeberg.org/duras/tbls";
      license = lib.licenses.isc;
      mainProgram = "tbls";
    };
  };

  x509 = osuper.x509.overrideAttrs (old: {
    version = "1.3.0";
    src = fetchurl {
      url = "https://github.com/mirleft/ocaml-x509/releases/download/v1.3.0/x509-1.3.0.tbz";
      hash = "sha256-GSHGSdihVd/pGXt/SkqnjJj4kw2/QwPH730hvPA+sx4=";
    };
    minimalOCamlVersion = "4.13";
    propagatedBuildInputs = old.propagatedBuildInputs ++ [
      mirage-crypto-rng
      ptime
    ];
  });

  zstd = buildDunePackage {
    pname = "zstd";
    version = "0.4";
    src = builtins.fetchurl {
      url = "https://github.com/ygrek/ocaml-zstd/releases/download/v0.4/zstd-0.4.tbz";
      sha256 = "0481m7rfk21n1wxqnczbpfmqkh8qky9wgvs9pl24xscmw91qd5n1";
    };
    nativeBuildInputs = [ pkg-config ];
    propagatedBuildInputs = [
      integers
      ctypes
      zstd-oc
    ];
    doCheck = true;
    checkInputs = [ extlib ];
  };
}
// (if lib.versionAtLeast osuper.ocaml.version "5.1" then janeStreet_0_17 else janeStreet_0_16)
// (
  if lib.hasPrefix "5." osuper.ocaml.version then
    (import ./ocaml5.nix {
      inherit
        cacert
        oself
        osuper
        stdenv
        lib
        makeWrapper
        nix-eval-jobs
        fetchFromGitHub
        fetchurl
        ;
    })
  else
    { }
)
// (
  # No version supported on 5.0
  if
    (lib.versionAtLeast osuper.ocaml.version "4.14" && !(lib.versionAtLeast osuper.ocaml.version "5.0"))
    || lib.versionAtLeast osuper.ocaml.version "5.1"
  then
    (import ./melange-packages.nix {
      inherit
        oself
        fetchFromGitHub
        lib
        jq
        ;
    })
  else
    { }
)
