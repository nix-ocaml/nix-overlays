{
  buildDunePackage,
  fetchurl,
  lib,
  fmt,
  logs,
}:

buildDunePackage {
  pname = "tally";
  version = "0.0.4";
  minimalOCamlVersion = "5.5";
  src = fetchurl {
    url = "https://git.robur.coop/robur/tally/releases/download/v0.0.4/tally-0.0.4.tbz";
    hash = "sha256-BVBLppy5xmOodLVitIS8I9w/GLvDZYcgzFdZ1h6Td40=";
  };
  propagatedBuildInputs = [
    fmt
    logs
  ];
  meta = {
    description = "Collecting metrics of OCaml applications";
    homepage = "https://git.robur.coop/robur/tally";
    license = lib.licenses.agpl3Plus;
    badPlatforms = lib.platforms.windows;
  };
}
