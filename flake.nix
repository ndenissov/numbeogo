{
  description = "Desktop GUI application for comparing country metrics from Numbeo";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          linuxDeps = [
            pkgs.libGL
            pkgs.libx11
            pkgs.libxcursor
            pkgs.libxi
            pkgs.libxinerama
            pkgs.libxrandr
            pkgs.libxxf86vm
          ];
          numbeogo = pkgs.buildGo126Module {
            pname = "numbeogo";
            version = "1.0.2";

            src = ./gui;
            subPackages = [ "cmd/fyne" ];
            tags = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ "x11" ];

            vendorHash = "sha256-N88NL2ipiPXMgt4zNUdEwP5QjrCdCQfaavFtBa2FuQk=";

            nativeBuildInputs = [
              pkgs.pkg-config
            ]
            ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
              pkgs.makeWrapper
            ];

            buildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux linuxDeps;

            postInstall = ''
              mv "$out/bin/fyne" "$out/bin/numbeogo"
            ''
            + pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
              wrapProgram "$out/bin/numbeogo" \
                --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath linuxDeps}"
            '';

            meta = {
              description = "Desktop GUI application for comparing country metrics from Numbeo";
              homepage = "https://github.com/ndenissov/numbeogo";
              license = pkgs.lib.licenses.mit;
              mainProgram = "numbeogo";
            };
          };
        in
        {
          default = numbeogo;
          inherit numbeogo;
        }
      );

      apps = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          app = {
            type = "app";
            program = pkgs.lib.getExe self.packages.${system}.numbeogo;
            meta.description = "Run Numbeo GUI";
          };
        in
        {
          default = app;
          numbeogo = app;
        }
      );
    };
}
