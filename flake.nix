{
  description = "Anno Lab Python, frontend and service development tools";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
      ];
      forSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          python = pkgs.python311;
          redis7 = pkgs.callPackage ./nix/redis7.nix { };
          annoCli = pkgs.writeShellScriptBin "anno-lab" ''
            exec python -m anno_lab.cli "$@"
          '';
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              python
              uv
              just
              git
              pkg-config
              basedpyright
              nodejs_22
              typescript-language-server
              vscode-js-debug
              postgresql_16
              redis7
              docker-client
              docker-compose
              annoCli
            ];
            UV_PYTHON = "${python}/bin/python3";
            UV_PYTHON_DOWNLOADS = "never";
            UV_PYTHON_PREFERENCE = "only-system";
            UV_PROJECT_ENVIRONMENT = ".venv-nix";
            PYTHONNOUSERSITE = "1";
            shellHook = ''
              export SSL_CERT_FILE="${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
              export PATH="$PWD/.venv-nix/bin:$PATH"
              export PYTHONPATH="$PWD/backend''${PYTHONPATH:+:$PYTHONPATH}"
            ''
            + pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
              export LD_LIBRARY_PATH="${
                pkgs.lib.makeLibraryPath [
                  pkgs.stdenv.cc.cc.lib
                  pkgs.zlib
                ]
              }''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
            '';
          };
        }
      );
      formatter = forSystems (system: (import nixpkgs { inherit system; }).nixfmt);
    };
}
