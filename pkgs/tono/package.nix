{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  fetchurl,
  callPackage,
  temurin-bin-25,
  makeWrapper,
  fontconfig,
  libGL,
  libnotify,
  libx11,
  mpv,
}:

let
  version = "0-unstable-2026-11-20";
  src = fetchFromGitHub {
    owner = "masegraye";
    repo = "tono";
    rev = "ff7af362920add6ab8949d1e8f5514729c324b82";
    hash = "sha256-iZlghu9mDYysaHc3qqouEOYTDlxuxxWLhJPEyfTbels=";
  };

  kotlinCli = fetchurl {
    url = "https://packages.jetbrains.team/maven/p/amper/amper/org/jetbrains/kotlin/kotlin-cli/0.14.0/kotlin-cli-0.14.0-dist.tgz";
    hash = "sha256-aREs68H9sUySohMkQYLQg0iW5xs9lBG46MGFQNoohKY=";
  };

  # Use the Ghostty revision in Tono's native/GHOSTTY.lock for its JVM bindings.
  ghosttySrc =
    (builtins.fetchTree {
      type = "tarball";
      url = "https://tip.files.ghostty.org/83fb95624b0439ee660c2679b43b38c8b63769cd/libghostty-vt-source.tar.gz";
      narHash = "sha256-uRtcTrlsOhUl1lBOwn+I2lc+dP9wDs0G8hxqr4T/5Vk=";
    }).outPath;
  ghosttyVt =
    (callPackage (ghosttySrc + "/nix/libghostty-vt.nix") {
      revision = "83fb956";
      optimize = "ReleaseFast";
    }).overrideAttrs
      {
        src = ghosttySrc;
      };

  # Amper resolves Maven dependencies during packaging. Pin the executable JAR
  # so transient files in Amper's dependency cache cannot affect the output hash.
  desktopJar = stdenvNoCC.mkDerivation {
    pname = "tono-desktop-jar";
    inherit version src;

    buildPhase = ''
      export HOME="$TMPDIR/home"
      mkdir -p "$HOME" "$TMPDIR/kotlin"
      tar -xzf ${kotlinCli} -C "$TMPDIR/kotlin"
      export JAVA_HOME=${temurin-bin-25}
      export KOTLIN_TOOLCHAIN_DISTRIBUTION_DIR="$TMPDIR/kotlin"

      "$JAVA_HOME/bin/java" @"$TMPDIR/kotlin/kotlin-cli.args" \
        -Duser.home="$HOME" -XX:ActiveProcessorCount="$NIX_BUILD_CORES" \
        -cp "$TMPDIR/kotlin/lib/*" org.jetbrains.amper.cli.MainKt \
        package --module desktopApp --format executable-jar
    '';

    installPhase = ''
      cp build/tasks/_desktopApp_executableJarJvm/desktopApp-jvm-executable.jar "$out"
    '';

    dontFixup = true;
    outputHashMode = "flat";
    outputHash = "sha256-3b+ztlYibbHO2Wzma++sMTT/+iz0mbnojBkNtyLSTI4=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "tono";
  inherit version src;

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 ${desktopJar} "$out/share/tono/tono.jar"
    install -Dm644 packaging/tono.desktop "$out/share/applications/tono.desktop"
    install -Dm644 packaging/icons/tono.svg "$out/share/icons/hicolor/scalable/apps/tono.svg"
    for size in 48 64 128 256 512; do
      install -Dm644 "packaging/icons/tono-$size.png" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/tono.png"
    done

    makeWrapper ${lib.getExe' temurin-bin-25 "java"} "$out/bin/tono" \
      --set GHOSTTY_VT_LIB ${ghosttyVt}/lib/libghostty-vt.so \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          fontconfig
          libGL
          libx11
          stdenv.cc.cc.lib
        ]
      } \
      --prefix PATH : ${
        lib.makeBinPath [
          fontconfig
          libnotify
          mpv
        ]
      } \
      --run '
        managedSocket=/run/rex/server.sock
        userSocket="''${XDG_RUNTIME_DIR:-/run/user/$UID}/rex/server.sock"
        if [[ ! -v REX_SERVER && ! -S "$userSocket" && -S "$managedSocket" && -O "$managedSocket" ]]; then
          export REX_SERVER="unix://$managedSocket"
        fi
      ' \
      --add-flags "--enable-native-access=ALL-UNNAMED --add-opens=java.desktop/sun.awt.X11=ALL-UNNAMED -jar $out/share/tono/tono.jar"

    runHook postInstall
  '';

  meta = {
    description = "Desktop client for the Rex terminal multiplexer";
    homepage = "https://github.com/masegraye/tono";
    license = lib.licenses.mit;
    mainProgram = "tono";
    platforms = [ "x86_64-linux" ];
  };
}
