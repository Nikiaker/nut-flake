{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = { self, nixpkgs }: 
  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    fetchurl = pkgs.fetchurl;
    packageOverrides = pkgs.callPackage ./python-packages.nix { inherit pkgs fetchurl; };
    pythonCustom = pkgs.python3.override { inherit packageOverrides; };
  in
  {
    devShells.${system}.default = pkgs.mkShell {
      packages = with pkgs; [ 
      	python3
        libusb1
        curl

        qt5.qtbase
        qt5.qtwayland
        qt5.qttools
        qt5.qtx11extras

        python3Packages.requests
        python3Packages.tqdm
        python3Packages.colorama
        python3Packages.beautifulsoup4
        python3Packages.urllib3
        python3Packages.pyusb
        python3Packages.pyqt5
        python3Packages.google-api-python-client
        python3Packages.google-auth-oauthlib
        python3Packages.pycryptodome
        #python3Packages.pycryptoplus # non-existent
        python3Packages.pyopenssl
        python3Packages.flask
        python3Packages.pillow
        python3Packages.zstandard
        python3Packages.future
        python3Packages.asn1
        python3Packages.filelock
        python3Packages.unidecode
        python3Packages.pycurl
        #python3Packages.qt-range-slider # non-existent
        python3Packages.watchdog
        python3Packages.certifi
        python3Packages.humanize
        python3Packages.markupsafe

        (pythonCustom.withPackages(p: [ p.pycryptoplus p.qt-range-slider ]))
      ];

      shellHook = ''
        export QT_QPA_PLATFORM=wayland
      '';
    };
  };
}
