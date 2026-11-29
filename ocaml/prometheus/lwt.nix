{
  buildDunePackage,
  prometheus,
  prometheus-reporter,
  lwt,
  fmt,
  alcotest,
  alcotest-lwt,
}:

buildDunePackage {
  pname = "prometheus-lwt";
  inherit (prometheus) src version;
  propagatedBuildInputs = [
    prometheus
    lwt
  ];
  doCheck = true;
  checkInputs = [
    prometheus-reporter
    fmt
    alcotest
    alcotest-lwt
  ];
  meta = prometheus.meta // {
    description = "Lwt support for Prometheus monitoring";
  };
}
