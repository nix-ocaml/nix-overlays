{ pkgs, system }:
let
  inherit (pkgs) stdenv;
  filter = pkgs.callPackage ./filter.nix { };
  isDarwin = system == "aarch64-darwin" || system == "x86_64-darwin";
  extraIgnores =
    if isDarwin then
      filter.darwinIgnores
    else if system == "aarch64-linux" then
      filter.aarch64LinuxIgnores
    else
      [ ];
  framePointerPkgs =
    ocamlVersion:
    let
      packageSet = "ocamlPackages_${ocamlVersion}";
    in
    pkgs.extend (
      self: super: {
        # Some packages refer to pkgs.ocamlPackages directly. Keep it in the
        # same fixpoint as the versioned scope to avoid mixing OCaml versions.
        ocamlPackages = self.ocaml-ng.${packageSet};
        ocaml-ng = super.ocaml-ng // {
          "${packageSet}" = super.ocaml-ng.${packageSet}.overrideScope (
            _: osuper: {
              ocaml = osuper.ocaml.override {
                flambdaSupport = false;
                framePointerSupport = true;
              };
            }
          );
        };
      }
    );
  noFlambdaPkgs = pkgs.extend (
    self: super: {
      # Match Dune's aliases so dependencies use the same compiler.
      ocamlPackages = self.ocaml-ng.ocamlPackages_5_5_no_flambda;
      ocaml-ng = super.ocaml-ng // {
        ocamlPackages_5_5 = self.ocamlPackages;
      };
    }
  );
in

with filter;
{
  build_4_14 = ocamlCandidates {
    inherit pkgs;
    ocamlVersion = "4_14";
    extraIgnores = extraIgnores;
  };

  build_5_1 = ocamlCandidates {
    inherit pkgs;
    ocamlVersion = "5_1";
    extraIgnores = extraIgnores ++ ocaml5Ignores;
  };

  build_5_2 = ocamlCandidates {
    inherit pkgs;
    ocamlVersion = "5_2";
    extraIgnores = extraIgnores ++ ocaml5Ignores;
  };

  build_5_3 = ocamlCandidates {
    inherit pkgs;
    ocamlVersion = "5_3";
    extraIgnores = extraIgnores ++ ocaml5Ignores;
  };

  build_5_4 = ocamlCandidates {
    inherit pkgs;
    ocamlVersion = "5_4";
    extraIgnores = extraIgnores ++ ocaml5Ignores;
  };

  build_5_5 = ocamlCandidates {
    inherit pkgs;
    ocamlVersion = "5_5";
    extraIgnores = extraIgnores ++ ocaml5Ignores;
  };
  build_5_6 = ocamlCandidates {
    inherit pkgs;
    ocamlVersion = "5_6";
    extraIgnores = extraIgnores ++ ocaml5Ignores;
  };

  build_5_5_fp = ocamlCandidates {
    pkgs = framePointerPkgs "5_5";
    ocamlVersion = "5_5";
    extraIgnores = extraIgnores ++ ocaml5Ignores;
  };

  build_5_5_no_flambda = ocamlCandidates {
    pkgs = noFlambdaPkgs;
    ocamlVersion = "5_5_no_flambda";
    extraIgnores = extraIgnores ++ ocaml5Ignores;
  };

  build_top-level-packages = {
    inherit (pkgs)
      terraform
      fff-cli
      fff-mcp
      fff-nvim
      git-cow
      tmux
      ;
  }
  // (
    if stdenv.isLinux then
      {
        inherit (pkgs) kubernetes;
        # disabled after musl 1.2.5 upgrade. should be easy to find / replace
        # lseek{64,} but likely not worth it as we'd like to move to the static
        # branch in the future.
      }
    else
      { }
  );

  arm64_4_14 = (
    if system == "x86_64-linux" then
      crossTarget pkgs.pkgsCross.aarch64-multiplatform-musl "4_14"
    else
      { }
  );

  musl_4_14 = (if system == "x86_64-linux" then crossTarget pkgs.pkgsCross.musl64 "4_14" else { });

  arm64_5_1 = (
    if system == "x86_64-linux" then
      crossTarget pkgs.pkgsCross.aarch64-multiplatform-musl "5_1"
    else
      { }
  );

  musl_5_1 = (if system == "x86_64-linux" then crossTarget pkgs.pkgsCross.musl64 "5_1" else { });

  arm64_5_2 = (
    if system == "x86_64-linux" then
      crossTarget pkgs.pkgsCross.aarch64-multiplatform-musl "5_2"
    else
      { }
  );

  musl_5_2 = (if system == "x86_64-linux" then crossTarget pkgs.pkgsCross.musl64 "5_2" else { });

  arm64_5_3 = (
    if system == "x86_64-linux" then
      crossTarget pkgs.pkgsCross.aarch64-multiplatform-musl "5_3"
    else
      { }
  );

  musl_5_3 = (if system == "x86_64-linux" then crossTarget pkgs.pkgsCross.musl64 "5_3" else { });

  arm64_5_4 = (
    if system == "x86_64-linux" then
      crossTarget pkgs.pkgsCross.aarch64-multiplatform-musl "5_4"
    else
      { }
  );

  musl_5_4 = (if system == "x86_64-linux" then crossTarget pkgs.pkgsCross.musl64 "5_4" else { });

  arm64_5_5 = (
    if system == "x86_64-linux" || system == "aarch64-linux" then
      crossTarget pkgs.pkgsCross.aarch64-multiplatform-musl "5_5"
    else
      { }
  );

  musl_5_5 =
    if system == "x86_64-linux" then
      crossTarget pkgs.pkgsCross.musl64 "5_5"
    else if system == "aarch64-linux" then
      crossTarget pkgs.pkgsCross.aarch64-multiplatform-musl "5_5"
    else
      { };

  arm64_5_6 = (
    if system == "x86_64-linux" || system == "aarch64-linux" then
      crossTarget pkgs.pkgsCross.aarch64-multiplatform-musl "5_6"
    else
      { }
  );

  musl_5_6 =
    if system == "x86_64-linux" then
      crossTarget pkgs.pkgsCross.musl64 "5_6"
    else if system == "aarch64-linux" then
      crossTarget pkgs.pkgsCross.aarch64-multiplatform-musl "5_6"
    else
      { };

  # mingw cross-compilation (Windows) - only OCaml 5.4+ supported
  mingw_5_4 = (if system == "x86_64-linux" then crossTarget pkgs.pkgsCross.mingwW64 "5_4" else { });
  mingw_5_5 = (if system == "x86_64-linux" then crossTarget pkgs.pkgsCross.mingwW64 "5_5" else { });
}
