# Miniflux RSS reader, backed by local PostgreSQL. The database is
# migrated from the Docker deployment (db "feed"), so the admin user
# comes from the restored dump and we don't create one here.
{ ... }:

{
  services.miniflux = {
    enable = true;
    createDatabaseLocally = true;
    config = {
      LISTEN_ADDR = "127.0.0.1:2000";
      CREATE_ADMIN = false;
    };
  };
}
