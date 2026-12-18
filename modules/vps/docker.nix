# Docker daemon for the services that stay containerized
# (wallabag + friends, send2ereader).
{ ... }:

{
  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };
}
