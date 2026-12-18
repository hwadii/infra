# Calibre-Web serving the exondation library. Migrated from the
# linuxserver/calibre-web Docker container: app.db lives in
# /var/lib/calibre-web and the library in /var/lib/books.
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.calibre ];

  nixpkgs.overlays = [
    # pytest-check fails its own test suite on aarch64, which
    # breaks the flask-limiter -> calibre-web build chain.
    (final: prev: {
      python314Packages = prev.python314Packages.overrideScope (
        pyFinal: pyPrev: {
          pytest-check = pyPrev.pytest-check.overridePythonAttrs (_: {
            doCheck = false;
          });
          flask-limiter = pyPrev.flask-limiter.overridePythonAttrs (_: {
            doCheck = false;
          });
        }
      );
    })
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
    package = pkgs.calibre-web.overridePythonAttrs (old: {
      dependencies = old.dependencies ++ old.optional-dependencies.kobo;
    });
    listen = {
      ip = "127.0.0.1";
      port = 8083;
    };
  };
}
