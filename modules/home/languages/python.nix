{ pkgs, ... }:

{
  home.packages = with pkgs; [
    uv
    pyrefly
    ruff
  ];
}
