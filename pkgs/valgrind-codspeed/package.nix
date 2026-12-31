{
  lib,
  stdenv,
  fetchFromGitHub,
  autoconf,
  automake,
  libtool,
  gnumake,
  perl,
  pkg-config,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "valgrind-codspeed";
  version = "3.26.0-0codspeed14";

  src = fetchFromGitHub {
    owner = "CodSpeedHQ";
    repo = "valgrind-codspeed";
    rev = "refs/tags/${finalAttrs.version}";
    hash = "sha256-JAf7kVkK0m1WukCxIokq4cJq3PcXGmkdeaIM0rNYdKQ=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    autoconf
    automake
    libtool
    gnumake
    perl
    pkg-config
    python3
  ];

  # Valgrind tool objects link -nodefaultlibs without glibc TLS.
  hardeningDisable = [
    "stackprotector"
    "fortify"
    "fortify3"
  ];

  configureFlags = [ "--enable-only64bit" ];
  enableParallelBuilding = true;
  separateDebugInfo = true;

  preConfigure = ''
    ./autogen.sh
  '';

  meta = {
    description = "Valgrind fork with CodSpeed CPU simulation support";
    homepage = "https://github.com/CodSpeedHQ/valgrind-codspeed";
    changelog = "https://github.com/CodSpeedHQ/valgrind-codspeed/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "valgrind";
  };
})
