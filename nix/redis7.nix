{
  lib,
  stdenv,
  fetchurl,
  openssl,
  pkg-config,
  tcl,
  which,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "redis";
  version = "7.2.16";
  src = fetchurl {
    url = "https://download.redis.io/releases/redis-${finalAttrs.version}.tar.gz";
    hash = "sha256-lgqOwV40/0Dlf/FoN7JrM72B8tptJEl7tj3lMqMjoY4=";
  };
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ openssl ];
  makeFlags = [
    "PREFIX=$(out)"
    "MALLOC=libc"
    "BUILD_TLS=yes"
  ];
  enableParallelBuilding = true;
  doCheck = false;
  doInstallCheck = true;
  installCheckPhase = ''
    "$out/bin/redis-server" --version | grep 'v=${finalAttrs.version}'
  '';
  meta = {
    description = "Redis 7 tools for Anno Lab's documented service baseline";
    homepage = "https://redis.io";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
