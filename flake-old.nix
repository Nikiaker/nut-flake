{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixpkgs2.url = "github:nixos/nixpkgs/3f79fee1404cb3987e9ffb8b51a9f47a8d980c0e";
  };

  outputs = { self, nixpkgs, nixpkgs2 }: 
  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    pkgs2 = nixpkgs2.legacyPackages.${system};

    fetchurl = pkgs.fetchurl;
    packageOverrides = pkgs.callPackage ./python-packages.nix { inherit pkgs fetchurl; };
    pythonCustom = pkgs.python3.override { inherit packageOverrides; };

    # Separate Python envs
    pythonPkgsMain = pkgs.python3.withPackages (ps: [
      ps.requests ps.tqdm ps.colorama ps.beautifulsoup4
      ps.urllib3 ps.pyusb ps.pyqt5 ps.google-api-python-client
      ps.google-auth-oauthlib ps.pycryptodome ps.pyopenssl
      ps.flask ps.pillow ps.zstandard ps.future ps.asn1
      ps.filelock ps.unidecode ps.pycurl ps.certifi
      ps.humanize ps.markupsafe
    ]);

    pythonPkgsWatchdog = pkgs2.python3.withPackages (ps: [
      ps.watchdog
    ]);

    pythonPkgsCustom = pythonCustom.withPackages (ps: [
      ps.pycryptoplus
      ps.qt-range-slider
    ]);

    # Merge them using buildEnv
    mergedPythonEnv = pkgs.buildEnv {
      name = "merged-python-env";
      paths = [ pythonPkgsMain pythonPkgsWatchdog pythonPkgsCustom ];
    };
  in
  {
    devShells.${system}.default = pkgs.mkShell {
      packages = with pkgs; [ 
        mergedPythonEnv
        libusb1
        curl
        qt5.qtbase
        qt5.qtwayland
        qt5.qttools
        qt5.qtx11extras
      ];

      shellHook = ''
        export QT_QPA_PLATFORM=wayland
      '';
    };
  };
}
