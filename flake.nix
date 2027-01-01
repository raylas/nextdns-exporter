{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachSystem
      [
        "aarch64-linux"
        "x86_64-linux"
        "aarch64-darwin"
      ]
      (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
          };
          version = self.shortRev or self.dirtyShortRev or "dev";
        in
        {
          packages.default = pkgs.buildGoModule {
            pname = "nextdns-exporter";
            inherit version;
            src = self;
            vendorHash = "sha256-v1WKRr6i2n9bv4VPpn21sovtbJHorfA4Zc/d9jRJbVU=";

            env.CGO_ENABLED = "0";
            ldflags = [
              "-s"
              "-w"
              "-X main.version=${version}"
            ];

            # False values to satisfy environment checks.
            preCheck = ''
              export NEXTDNS_PROFILE=bhu7e3 NEXTDNS_API_KEY=1234567890abcdef
            '';

            meta.mainProgram = "nextdns-exporter";
          };

          devShells.default = pkgs.mkShellNoCC {
            buildInputs = with pkgs; [
              go
              gopls
              golangci-lint-langserver
            ];

            CGO_ENABLED = "0";
          };
        }
      )
    // {
      nixosModules.default = import ./module.nix self;
    };
}
