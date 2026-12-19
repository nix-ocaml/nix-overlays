{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  git,
  coreutils,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "git-cow";
  version = "0.7.1";

  src = fetchFromGitHub {
    owner = "gabrielkoerich";
    repo = "git-cow";
    rev = "v${finalAttrs.version}";
    hash = "sha256-1ZR852UUHD+Z3HzUWN2AUCAmAhMN6fnHiXXkuQov1QA=";
  };

  cargoHash = "sha256-BoZa6msqdwRjqv/RD4bMPr82jpdSyqne+Yo+hqA18iQ=";

  nativeBuildInputs = [ makeWrapper ];
  nativeCheckInputs = [ git ];

  postInstall = ''
    wrapProgram "$out/bin/git-cow" \
      --prefix PATH : ${lib.makeBinPath ([ git ] ++ lib.optional stdenv.hostPlatform.isLinux coreutils)}
  '';

  meta = {
    description = "Copy-on-write Git worktrees with shared build caches";
    homepage = "https://github.com/gabrielkoerich/git-cow";
    license = lib.licenses.mit;
    mainProgram = "git-cow";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
