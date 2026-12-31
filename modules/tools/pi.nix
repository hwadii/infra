{ pkgs-unstable, ... }:

{
  home.packages = [ pkgs-unstable.pi-coding-agent ];

  home.file.".pi/agent" = {
    source = ../../config/pi;
    recursive = true;
  };
}
