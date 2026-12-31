{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    cargo
    curl
    gcc
    git
    htop
    nixd
    nixfmt
    rustc
    stow
    tree
    vim
    wget
  ];
}
