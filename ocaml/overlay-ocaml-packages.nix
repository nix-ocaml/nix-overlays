{
  overlays,
  super,
  updateOCamlPackages ? false,
  ...
}:

let
  inherit (super) lib callPackage ocaml-ng;
  ocamlVersions = [
    "4_12"
    "4_13"
    "4_14"
    "5_0"
    "5_1"
    "5_2"
    "5_3"
    "5_4"
    "5_5"
    "5_6"
    "trunk"
    "jst"
  ];
  newOCamlScope =
    {
      major_version,
      minor_version,
      patch_version,
      src,
      ...
    }@extraOpts:
    ocaml-ng.mkOcamlPackages (
      (callPackage (import (super.path + "/pkgs/development/compilers/ocaml/generic.nix") {
        inherit major_version minor_version patch_version;
      }) { }).overrideAttrs
        (
          o:
          {
            inherit src;
          }
          // (
            if lib.isFunction (extraOpts.overrideAttrs or null) then extraOpts.overrideAttrs o else extraOpts
          )
        )
    );

  custom-ocaml-ng =
    ocaml-ng
    // (
      if !(ocaml-ng ? "ocamlPackages_trunk") then
        {
          ocamlPackages_4_12 = ocaml-ng.ocamlPackages_4_12.overrideScope (
            oself: osuper: {
              ocaml = osuper.ocaml.overrideAttrs (_: {
                src = super.fetchFromGitHub {
                  owner = "ocaml";
                  repo = "ocaml";
                  rev = "4.12.1";
                  hash = "sha256-xIBRHPG0cmhKr0mYp+wKl1a9Bo0PYX2Uc8VO7lCMVzM=";
                };
              });
            }
          );
          ocamlPackages_4_13 = ocaml-ng.ocamlPackages_4_13.overrideScope (
            oself: osuper: {
              ocaml = osuper.ocaml.overrideAttrs (_: {
                src = super.fetchFromGitHub {
                  owner = "ocaml";
                  repo = "ocaml";
                  rev = "4.13.1";
                  hash = "sha256-Mq4mQ9ZgzSpw21b2s55fPsA7rKqXCESr+TAg6PfzU8Q=";
                };
              });
            }
          );
          ocamlPackages_4_14 = ocaml-ng.ocamlPackages_4_14.overrideScope (
            oself: osuper: {
              ocaml = osuper.ocaml.overrideAttrs (_: {
                version = "4.14.5";
                src = super.fetchFromGitHub {
                  owner = "ocaml";
                  repo = "ocaml";
                  rev = "4.14.5";
                  hash = "sha256-qZbvgQmgT8JrLaG50GfULhUF5+lzAgBM5EJGHhA5LiI=";
                };
                hardeningDisable = [ "strictoverflow" ];
              });
            }
          );
          ocamlPackages_5_0 = ocaml-ng.ocamlPackages_5_0.overrideScope (
            oself: osuper: {
              ocaml = osuper.ocaml.overrideAttrs (_: {
                src = super.fetchFromGitHub {
                  owner = "ocaml";
                  repo = "ocaml";
                  rev = "5.0.0";
                  hash = "sha256-pQrbncjIYrrreJS7LV+Z5J0AhAikD+94MHnZ3ChHF9w=";
                };

              });
            }
          );
          ocamlPackages_5_1 = ocaml-ng.ocamlPackages_5_1.overrideScope (
            oself: osuper: {
              ocaml = osuper.ocaml.overrideAttrs (old: {
                patches = (old.patches or [ ]) ++ [ ./ocaml-14933.patch ];
                src = super.fetchFromGitHub {
                  owner = "ocaml";
                  repo = "ocaml";
                  rev = "5.1.1";
                  hash = "sha256-uSmTpDUVhj9niON65B9sc/8PBgurS3nIOx4dJjJiUqc=";
                };
              });
            }
          );

          ocamlPackages_5_2 = ocaml-ng.ocamlPackages_5_2.overrideScope (
            oself: osuper: {
              ocaml = osuper.ocaml.overrideAttrs (old: {
                patches = (old.patches or [ ]) ++ [ ./ocaml-14933.patch ];
                src = super.fetchFromGitHub {
                  owner = "ocaml";
                  repo = "ocaml";
                  rev = "5.2.1";
                  hash = "sha256-SjTHht2s9Vc5fIfkWkHwOl7qgaNY72qt1TX5hco42Zs=";
                };
              });
            }
          );

          ocamlPackages_5_3 = ocaml-ng.ocamlPackages_5_3.overrideScope (
            oself: osuper: {
              ocaml = osuper.ocaml.overrideAttrs (old: {
                patches = (old.patches or [ ]) ++ [ ./ocaml-14933.patch ];
                hardeningDisable = [ "strictoverflow" ];
                src = super.fetchFromGitHub {
                  owner = "ocaml";
                  repo = "ocaml";
                  rev = "5.3.0";
                  hash = "sha256-OxvfM0OF1XjtAMgAd+4Lm67iMKV7PD1sFmGPYn/yUBY=";
                };
                postPatch = ''
                  substituteInPlace "runtime/caml/camlatomic.h" \
                    --replace-fail "#ifdef CAML_INTERNALS" "" \
                    --replace-fail "#endif /* CAML_INTERNALS */" ""
                '';
              });
            }
          );

          ocamlPackages_5_4 = ocaml-ng.ocamlPackages_5_4.overrideScope (
            oself: osuper: {
              ocaml = osuper.ocaml.overrideAttrs (old: {
                patches = (old.patches or [ ]) ++ [ ./ocaml-14933.patch ];
                hardeningDisable = [ "strictoverflow" ];
                src = super.fetchFromGitHub {
                  owner = "ocaml";
                  repo = "ocaml";
                  rev = "5.4.1";
                  hash = "sha256-AGvdzJyn//Q7pc1SfoKQjX68EROSUE84bfkLCtMxq1k=";
                  fetchSubmodules = true;
                };
                postPatch = ''
                  substituteInPlace "runtime/caml/camlatomic.h" \
                    --replace-fail "#ifdef CAML_INTERNALS" "" \
                    --replace-fail "#endif /* CAML_INTERNALS */" ""
                '';
              });
            }
          );

          ocamlPackages_5_5 = newOCamlScope {
            major_version = "5";
            minor_version = "5";
            patch_version = "2";
            hardeningDisable = [ "strictoverflow" ];
            postPatch = "";
            patches = [ ];
            src = super.fetchFromGitHub {
              owner = "ocaml";
              repo = "ocaml";
              rev = "5.5.2";
              hash = "sha256-MEKiY6/vXebl1f9WRIlm/89f6UU+PTyxItSJ2KsNgfo=";
              fetchSubmodules = true;
            };
          };

          ocamlPackages_5_5_introcaml = newOCamlScope {
            major_version = "5";
            minor_version = "5";
            patch_version = "0";
            hardeningDisable = [ "strictoverflow" ];
            postPatch = "";
            patches = [ ./ocaml-14933.patch ];
            src = super.fetchFromGitHub {
              owner = "let-def";
              repo = "ocaml";
              rev = "introcaml1";
              hash = "sha256-eRI/STs0IrNp8S3IN8KgDBGvg1s07FV6fU+AiDRCi0g=";
              fetchSubmodules = true;
            };
            doCheck = false;
          };

          ocamlPackages_5_6 = newOCamlScope {
            major_version = "5";
            minor_version = "6";
            patch_version = "0+trunk";
            hardeningDisable = [ "strictoverflow" ];
            postPatch = "";
            src = super.fetchFromGitHub {
              owner = "ocaml";
              repo = "ocaml";
              rev = "b5464b0ad8e263db5901d21864dc3c5108c8e4f1";
              hash = "sha256-3u9hSBZUSUwJyqRkSwjvxQhwa/BtpOVUM7yiXhPgtn8=";
              fetchSubmodules = true;
            };
          };

          ocamlPackages_trunk = newOCamlScope {
            major_version = "5";
            minor_version = "7";
            patch_version = "0+trunk";
            hardeningDisable = [ "strictoverflow" ];
            postPatch = "";
            src = super.fetchFromGitHub {
              owner = "ocaml";
              repo = "ocaml";
              rev = "cfa217c8955fe51d4a767c87d6a53ff0177b4ccc";
              hash = "sha256-x4LxlWTBokxyowc+uhg/f4oTUJ/QO8Vbtzgrw+ekny0=";
              fetchSubmodules = true;
            };
          };

          ocamlPackages_jst = ocaml-ng.ocamlPackages_4_14.overrideScope (
            oself: osuper: {
              ocaml =
                (callPackage (import (super.path + "/pkgs/development/compilers/ocaml/generic.nix") {
                  major_version = "4";
                  minor_version = "14";
                  patch_version = "1+jst";
                }) { }).overrideAttrs
                  (o: {
                    src = super.fetchFromGitHub {
                      owner = "ocaml-flambda";
                      repo = "ocaml-jst";
                      rev = "e3076d2e7321a8e8ff18e560ed7a55d6ff0ebf04";
                      hash = "sha256-y5p73ZZtwkgUzvCHlE9nqA2OdlDbYWr8wnWRhYH82hE=";
                    };
                    hardeningDisable = [ "strictoverflow" ];
                  });

              dune_3 = osuper.dune_3.overrideAttrs (_: {
                postPatch = ''
                  substituteInPlace boot/bootstrap.ml --replace-fail 'v >= (5, 0, 0)' "true"
                  substituteInPlace boot/duneboot.ml --replace-fail 'ocaml_version >= (5, 0)' "true"
                  substituteInPlace src/ocaml-config/ocaml_config.ml --replace-fail 'version >= (5, 0, 0)' "true"
                  substituteInPlace src/ocaml/version.ml --replace-fail 'version >= (5, 0, 0)' "true"
                '';
              });
            }
          );

        }
      else
        { }
    );

  overlaySinglePackageSet = pkgSet: builtins.foldl' (acc: x: acc.overrideScope x) pkgSet overlays;

  overlayOCamlPackages =
    version:
    lib.nameValuePair "ocamlPackages_${version}" (
      overlaySinglePackageSet custom-ocaml-ng."ocamlPackages_${version}"
    );

  oPs = lib.listToAttrs (map overlayOCamlPackages ocamlVersions);

in

rec {
  ocaml-ng =
    custom-ocaml-ng
    // oPs
    // {
      ocamlPackages = overlaySinglePackageSet custom-ocaml-ng.ocamlPackages;
      ocamlPackages_latest = oPs.ocamlPackages_5_5;
      ocamlPackages_5_5_no_flambda = oPs.ocamlPackages_5_5.overrideScope (
        _: osuper: {
          ocaml = osuper.ocaml.override {
            flambdaSupport = false;
            framePointerSupport = false;
          };
          # Match Dune's development shell for binary cache reuse.
          odoc = osuper.odoc.overrideAttrs (_: {
            doCheck = false;
          });
        }
      );
    };
  ocamlPackages =
    if updateOCamlPackages then
      overlaySinglePackageSet super.ocamlPackages
    else
      ocaml-ng.ocamlPackages_5_5;
  ocamlPackages_latest =
    if updateOCamlPackages then
      overlaySinglePackageSet super.ocamlPackage_latest
    else
      ocaml-ng.ocamlPackages_latest;
  ocaml = ocamlPackages.ocaml;
}
