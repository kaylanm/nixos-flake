{
  config,
  lib,
  pkgs,
  ...
}:

{
  virtualisation.oci-containers = {
    backend = "podman";
    containers = {
      homeAssistant = {
        environment.TZ = "America/New_York";
        image = "ghcr.io/home-assistant/home-assistant:2026.12.0@sha256:c9919da0a62f34530d1c640e15c4ec145e86360e22c30d6c55fb59304824f6b6";
        extraOptions = [
          "--network=host"
        ];
        volumes = [
          "/var/lib/home-assistant:/config"
          "${pkgs.alarmo}:/config/custom_components/alarmo:ro"
          "/var/lib/ssl:/ssl"
        ];
      };
    };
  };

  # Refuse to mask an unmanaged installation with the read-only component mount.
  systemd.services.podman-homeAssistant = {
    path = [
      pkgs.coreutils
      pkgs.findutils
    ];
    preStart = lib.mkBefore ''
      ${pkgs.bash}/bin/bash ${./home-assistant/prepare-alarmo.sh} /var/lib/home-assistant
    '';
  };

  networking.firewall.allowedTCPPorts = [ 443 ];
}
