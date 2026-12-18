{ pkgs, ... }:

{
  services.caddy = {
    enable = true;
    virtualHosts = {
      "exondation.com".extraConfig = ''
        root * /var/www/exondation
        file_server /static/* browse
      '';
      "feed.exondation.com".extraConfig = ''
        reverse_proxy 127.0.0.1:2000
      '';
      "books.exondation.com".extraConfig = ''
        reverse_proxy 127.0.0.1:3001
      '';
      "calibre.exondation.com".extraConfig = ''
        reverse_proxy 127.0.0.1:8083
      '';
      "read.exondation.com".extraConfig = ''
        reverse_proxy 127.0.0.1:8084
      '';
      "adventofknitting.com".extraConfig = ''
        respond "Hello Knitters! 🧶"
      '';
    };
  };

  # Serve https://exondation.com from the VM; files are managed
  # manually under /var/www/exondation.
  systemd.tmpfiles.settings."10-exondation-www"."/var/www/exondation".d = {
    mode = "0755";
    user = "caddy";
    group = "caddy";
  };
}
