{
  buildDunePackage,
  fetchurl,
  lib,
  fmt,
  logs,
}:

buildDunePackage {
  pname = "tally";
  version = "0.0.2";
  minimalOCamlVersion = "5.5";
  src = fetchurl {
    url = "https://git.robur.coop/robur/tally/releases/download/v0.0.2/tally-0.0.2.tbz";
    hash = "sha256-/1IBmUrYOEz/IWhbJlow+DvXVjJCGGnV7E+vtxhiMI8=";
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
