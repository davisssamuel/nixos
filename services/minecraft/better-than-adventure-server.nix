{ pkgs, ... }:
let
  serverDir = "/home/sam/bta";
  serverJar = "bta.v8.0.1.server.jar";
in
{
  # Make sure the directory exists with correct ownership
  systemd.tmpfiles.rules = [
    "d ${serverDir} 0750 sam sam - -"
  ];

  systemd.services.bta-server = {
    description = "Better Than Adventure (Minecraft) Server";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];

    serviceConfig = {
      Type = "simple";
      User = "sam";
      Group = "sam";
      WorkingDirectory = serverDir;
      ExecStart = "${pkgs.temurin-jre-bin-17}/bin/java -Xmx4G -Xms2G -XX:+UseG1GC -XX:MaxGCPauseMillis=50 -jar ${serverDir}/${serverJar} nogui";
      Restart = "on-failure";
      RestartSec = "10s";

      # Optional hardening
      NoNewPrivileges = true;
      ProtectSystem = "full";
      ReadWritePaths = [ serverDir ];
    };
  };
}
