# Calibre-Web serving the exondation library. Migrated from the
# linuxserver/calibre-web Docker container: app.db lives in
# /var/lib/calibre-web and the library in /var/lib/books.
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.calibre ];

  nixpkgs.overlays = [
    (final: prev: {
      calibre-web = prev.calibre-web.overridePythonAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          # no-op: suppress version check
        '';
        dontCheckRuntimeDeps = true;
      });
    })
  ];

  services.calibre-web = {
    enable = true;
    user = "wadii";
    options = {
      enableBookUploading = true;
      enableKepubify = true;
      enableBookConversion = true;
      calibreLibrary = "/var/lib/books";
    };
    package =
      pkgs.calibre-web.overridePythonAttrs (old: {
        dependencies = old.dependencies ++ old.optional-dependencies.kobo;
      });
    listen = {
      ip = "127.0.0.1";
      port = 8083;
    };
  };
}
