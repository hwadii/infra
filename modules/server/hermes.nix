{
  inputs,
  pkgs,
  ...
}:

{
  services.hermes-agent = {
    enable = true;
    package = inputs.hermes-agent.packages.${pkgs.system}.messaging;
    addToSystemPackages = true;
    settings = {
      model.default = "z-ai/glm-5.3";
      webapp = {
        enabled = true;
        host = "127.0.0.1";
        port = 9120;
        public_url = "https://hermes.h.exondation.com";
      };
    };
    environmentFiles = [ "/var/lib/hermes/env" ];
  };
}
