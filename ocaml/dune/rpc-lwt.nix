{
  buildDunePackage,
  dune,
  dune-rpc,
  lwt,
  csexp,
  stdune,
}:

buildDunePackage {
  pname = "dune-rpc-lwt";
  inherit (dune) src version;

  propagatedBuildInputs = [
    csexp
    dune-rpc
    lwt
    stdune
  ];
  dontAddPrefix = true;
}
