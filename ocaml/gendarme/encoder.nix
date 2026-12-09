{
  buildDunePackage,
  gendarme,
  ppx_marshal_ext,
  format,
  name,
  description,
}:

buildDunePackage {
  pname = "gendarme-${name}";
  inherit (gendarme) src version;
  minimalOCamlVersion = "4.13";
  propagatedBuildInputs = [
    gendarme
    ppx_marshal_ext
    format
  ];
  meta = gendarme.meta // {
    inherit description;
  };
}
