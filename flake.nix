{
  description = "Development tools for the dotfiles repository";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { nixpkgs, ... }:
    {
      devShells = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              bash
              gcc
              gnumake
              nodejs-slim
              python3
              zsh

              deadnix
              nixfmt
              shellcheck
              shfmt
              statix

              bash-language-server
              lua-language-server
              ruff
              ty
              typescript
              typescript-language-server
              vscode-langservers-extracted
            ];
          };
        }
      );
    };
}
