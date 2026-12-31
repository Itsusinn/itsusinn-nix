{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  version = "5.8.3";
  releases = {
    x86_64-linux = {
      target = "x86_64-unknown-linux-musl";
      hash = "sha256-4NgN0eSUlGrSj8oeAoxU1xBO8lOCWL27RnHr/Kt5sTc=";
    };
    aarch64-linux = {
      target = "aarch64-unknown-linux-musl";
      hash = "sha256-VzvOZK/a7HtYzamc1hUL9GjxGa8P2r9B2c/M2+gz140=";
    };
    aarch64-darwin = {
      target = "aarch64-apple-darwin";
      hash = "sha256-NzrSGrsnghPBcbXVCjKlLj+Y/Q2fgSXwp0bEvBI5HcA=";
    };
  };
  system = stdenvNoCC.hostPlatform.system;
  release =
    releases.${system} or (throw "codspeed: unsupported system ${system}");
in
stdenvNoCC.mkDerivation {
  pname = "codspeed";
  inherit version;

  src = fetchurl {
    url = "https://github.com/CodSpeedHQ/codspeed/releases/download/v${version}/codspeed-runner-${release.target}.tar.gz";
    inherit (release) hash;
  };

  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 codspeed "$out/bin/codspeed"
    runHook postInstall
  '';

  meta = {
    description = "CodSpeed CLI runner for local and CI benchmarks";
    homepage = "https://github.com/CodSpeedHQ/codspeed";
    changelog = "https://github.com/CodSpeedHQ/codspeed/releases/tag/v${version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = builtins.attrNames releases;
    mainProgram = "codspeed";
  };
}
