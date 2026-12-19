{
  buildDunePackage,
  fsevents,
  cf-lwt,
  lwt,
  cmdliner,
  alcotest,
}:

buildDunePackage {
  pname = "fsevents-lwt";
  inherit (fsevents) version src meta;
  buildInputs = [ cmdliner ];
  propagatedBuildInputs = [
    fsevents
    cf-lwt
    lwt
  ];
  checkInputs = [ alcotest ];
  # The suite expects creation events for directories created before watching
  # starts, which FSEvents does not reliably deliver. irmin-watcher tests the backend.
  doCheck = false;
}
