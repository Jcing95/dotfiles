{
  services.adguardhome = {
    enable = true;
    port = 3380;
    host = "0.0.0.0";
    mutableSettings = false;
    settings = {
      schema_version = 33;
      dns = {
        bind_hosts = [ "0.0.0.0" ];
        port = 53;
        upstream_dns = [ "1.1.1.1" "1.0.0.1" ];
        bootstrap_dns = [ "1.1.1.1" "1.0.0.1" ];
        ratelimit = 0;
      };
      filtering = {
        rewrites = [
          { domain = "*.jcing.de"; answer = "192.168.0.121"; enabled = true; }
          # Public site: resolve via Cloudflare on the LAN too, since Traefik's
          # websecure entrypoint has no route or valid cert for it ("A"/"AAAA"
          # keep the upstream records).
          { domain = "utopia.jcing.de"; answer = "A"; enabled = true; }
          { domain = "utopia.jcing.de"; answer = "AAAA"; enabled = true; }
        ];
      };
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 ];
  };
}
