{
  pkgs,
  lib,
  bash,
  coreutils,
  fontconfig,
  freetype,
  glib,
  gtk2,
  libxcrypt-legacy,
  libx11,
  libxext,
  libxft,
  libxi,
  libxrender,
  libxtst,
  ncurses5,
  stdenv,
  util-linux,
  zlib,
}: let
  version = "2023.2";
  env = binName:
    pkgs.buildFHSEnv {
      inherit version;
      pname = binName;

      targetPkgs = _: let
        ncurses5-fhs = ncurses5.overrideAttrs (old: {
          configureFlags = old.configureFlags ++ ["--with-termlib"];
          postFixup = "";
        });
      in [
        ncurses5-fhs
        (ncurses5-fhs.override {unicodeSupport = false;})

        bash
        # Vivado's loader puts its bundled GMP 5 on LD_LIBRARY_PATH before calling coreutils
        (lib.hiPrio (coreutils.override {gmpSupport = false;}))
        fontconfig
        freetype
        glib
        gtk2
        libxcrypt-legacy
        stdenv.cc.cc
        util-linux
        libxext
        libx11
        libxrender
        libxtst
        libxi
        libxft
        zlib
      ];

      profile = ''
        source /home/hugom/.local/bin/Xilinx/Vivado/${version}/settings64.sh
      '';
      runScript = binName;

      meta = with lib; {
        description = "Xilinx Vivado";
        homepage = "https://www.xilinx.com/products/design-tools/vivado.html";
        license = licenses.unfree;
        mainProgram = binName;
      };
    };
in
  pkgs.symlinkJoin {
    name = "vivado";
    paths = map env ["vivado" "updatemem" "xsdb" "xsc" "xvlog" "xelab" "xsim"];
  }
