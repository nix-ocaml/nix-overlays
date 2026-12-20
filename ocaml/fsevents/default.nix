{
  lib,
  buildDunePackage,
  fetchurl,
  cf,
  ctypes,
  ctypes-foreign,
}:

buildDunePackage {
  pname = "fsevents";
  version = "0.4.0";
  src = fetchurl {
    url = "https://github.com/mirage/ocaml-fsevents/releases/download/0.4.0/fsevents-0.4.0.tbz";
    hash = "sha256-91rSSMXJ2zPvzrmnfkM/A9F9SNvHfQd83nvZ3srZ8N0=";
  };
  propagatedBuildInputs = [
    cf
    ctypes
    ctypes-foreign
  ];
  meta = {
    description = "OCaml bindings to macOS FSEvents";
    homepage = "https://github.com/mirage/ocaml-fsevents";
    license = lib.licenses.isc;
    platforms = lib.platforms.darwin;
  };
}
