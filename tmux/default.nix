{
  lib,
  stdenv,
  tmux,
  fetchFromGitHub,
  ncurses,
  jemalloc,
  zlib,
}:

tmux.overrideAttrs (old: {
  version = "next-3.9";
  src = fetchFromGitHub {
    owner = "tmux";
    repo = "tmux";
    rev = "f6ebea9400f2e8bfb6471bebfc5f1271b01a7a05";
    hash = "sha256-35P4OQ1sSR5fJ+XHr8kSflMtdHjzfeGiJoDjf01mjuc=";
  };
  patches = (old.patches or [ ]) ++ [
    ./osc7501-hook.patch
  ];
  buildInputs =
    (old.buildInputs or [ ]) ++ [ zlib ] ++ lib.optional stdenv.hostPlatform.isDarwin jemalloc;
  configureFlags =
    (old.configureFlags or [ ]) ++ lib.optional stdenv.hostPlatform.isDarwin "--enable-jemalloc";
  postPatch = (old.postPatch or "") + ''
    substituteInPlace regress/input-common.inc \
      regress/osc7501-root-subscriptions.sh \
      --replace-fail 'PATH=/bin:/usr/bin' '# Keep the Nix build PATH.'
  '';
  doCheck = true;
  checkPhase = ''
    runHook preCheck
    export TEST_TMUX="$PWD/tmux"
    export TERMINFO_DIRS="${ncurses}/share/terminfo"
    (
      cd regress
      sh osc7501-root.sh
      sh osc7501-root-subscriptions.sh
    )
    runHook postCheck
  '';
})
