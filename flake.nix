{
  description = "Development tools for fab-kernel";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          # Use the git hooks of the repository, for example the secret check before each commit.
          shellHook = "git config core.hooksPath .githooks";
          packages = pkgs.lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.bubblewrap ++ [
            pkgs.lychee
            pkgs.markdownlint-cli2
            pkgs.shellcheck
            pkgs.jq
            pkgs.gitleaks
          ];
        };
      });
    };
}
