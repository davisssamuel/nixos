{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    bash-language-server
    fzf
    lua-language-server
    neovim
    shfmt
    stylua
    tree-sitter
  ];
}
