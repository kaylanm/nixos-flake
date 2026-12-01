{ config, pkgs, ... }:

{
  virtualisation.oci-containers.containers = {
    bedrock-server = {
      environment = {
        ALLOW_CHEATS = "true";
        EULA = "true";
        DIFFICULTY = "1";
        SERVER_NAME = "Ryan Minecraft";
        TZ = "US/Eastern";
        VERSION = "LATEST";
        ALLOW_LIST_USERS =
        "ExInfernum:2533274799590022,Zavazone:2535423916767720,LunarCart175331:2535415429916730,TulinShark:2535464932198448,GreenBeastPug:2535459915268742,Nightowl7134:2535458962919233";
        OPS = "2533274799590022,2535415429916730,2535464932198448,2535459915268742,2535458962919233";
      };
      image = "docker.io/itzg/minecraft-bedrock-server:2026.12.0@sha256:3dedf71ad74825736d20b6ee351f21546f6cd7fac1241a64e75bc1f54f058046";
      ports = [ "0.0.0.0:19132:19132/udp" ];
      volumes = [ "/var/lib/bedrock-server:/data" ];
    };
  };

  networking.firewall.allowedUDPPorts = [ 19132 ];
}
