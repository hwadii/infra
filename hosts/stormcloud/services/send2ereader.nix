# send2ereader (books.exondation.com), a Node app with no nixpkgs
# package. The image is migrated from the Docker deployment on the
# old VPS (`docker save`/`docker load`, tagged send2ereader:latest).
{ ... }:

{
  virtualisation.oci-containers.containers.send2ereader = {
    image = "send2ereader:latest";
    ports = [ "127.0.0.1:3001:3001" ];
  };
}
