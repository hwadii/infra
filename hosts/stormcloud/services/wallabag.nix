# Wallabag (read.exondation.com). No native NixOS module exists, so we
# keep the Docker deployment, composed with oci-containers.
#
# Secrets live in two EnvironmentFiles (created during migration):
#   /var/lib/secrets/wallabag-db.env   (MYSQL_ROOT_PASSWORD, MYSQL_PASSWORD)
#   /var/lib/secrets/wallabag-app.env  (SYMFONY__ENV__DATABASE_PASSWORD)
{ pkgs, ... }:

{
  virtualisation.oci-containers = {
    backend = "docker";
    containers = {
      wallabag-redis = {
        image = "redis:8-alpine";
        extraOptions = [ "--network=wallabag" ];
      };
      wallabag-db = {
        image = "mariadb:12";
        extraOptions = [ "--network=wallabag" ];
        environment = {
          MYSQL_DATABASE = "wallabag";
          MYSQL_USER = "wallabag";
        };
        environmentFiles = [ "/var/lib/secrets/wallabag-db.env" ];
        volumes = [ "/var/lib/wallabag/mysql:/var/lib/mysql" ];
      };
      wallabag = {
        image = "wallabag/wallabag:2.6.14";
        extraOptions = [ "--network=wallabag" ];
        ports = [ "127.0.0.1:8084:80" ];
        volumes = [ "/var/lib/wallabag/images:/var/www/wallabag/web/assets/images" ];
        environment = {
          SYMFONY__ENV__DATABASE_DRIVER = "pdo_mysql";
          SYMFONY__ENV__DATABASE_HOST = "wallabag-db";
          SYMFONY__ENV__DATABASE_PORT = "3306";
          SYMFONY__ENV__DATABASE_NAME = "wallabag";
          SYMFONY__ENV__DATABASE_USER = "wallabag";
          SYMFONY__ENV__DATABASE_CHARSET = "utf8mb4";
          SYMFONY__ENV__DATABASE_TABLE_PREFIX = "wallabag_";
          SYMFONY__ENV__MAILER_DSN = "smtp://127.0.0.1";
          SYMFONY__ENV__FROM_EMAIL = "wallabag@example.com";
          SYMFONY__ENV__DOMAIN_NAME = "https://read.exondation.com";
          SYMFONY__ENV__SERVER_NAME = "Wallabag";
        };
        environmentFiles = [ "/var/lib/secrets/wallabag-app.env" ];
        dependsOn = [
          "wallabag-db"
          "wallabag-redis"
        ];
      };
    };
  };

  # oci-containers can't declare docker networks, so make sure the
  # wallabag network exists before the containers start.
  systemd.services.docker-network-wallabag = {
    description = "Create the wallabag docker network";
    after = [ "docker.service" ];
    requires = [ "docker.service" ];
    before = [
      "docker-wallabag.service"
      "docker-wallabag-db.service"
      "docker-wallabag-redis.service"
    ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    path = [ pkgs.docker ];
    script = ''
      docker network inspect wallabag >/dev/null 2>&1 || docker network create wallabag
    '';
  };
}
