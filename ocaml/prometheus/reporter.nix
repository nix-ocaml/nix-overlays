{
  buildDunePackage,
  prometheus,
  fmt,
  re,
  logs,
  mirage-mtime,
  alcotest,
}:

buildDunePackage {
  pname = "prometheus-reporter";
  inherit (prometheus) src version;
  propagatedBuildInputs = [
    prometheus
    fmt
    re
    logs
    mirage-mtime
  ];
  doCheck = true;
  checkInputs = [ alcotest ];
  meta = prometheus.meta // {
    description = "Text reporting and runtime metrics for Prometheus";
  };
}
