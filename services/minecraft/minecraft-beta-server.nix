{
  pkgs,
  ...
}:
let
  serverJar = pkgs.fetchurl {
    url = "omniarchivevault:archive/java/server-beta/b1.7/b1.7.3.jar";
    sha256 = "0kdsg579ar793bqwz8a249sm6gas624rqdhmiw1hp9i599z14fh3";
  };

  dataDir = "/var/lib/minecraft-beta";
  java = pkgs.temurin-jre-bin-8;
in
{
  users.groups.minecraft = { };
  users.users.minecraft = {
    isSystemUser = true;
    group = "minecraft";
    home = dataDir;
    createHome = true;
  };

  systemd.services.minecraft-beta = {
    description = "Minecraft b1.7.3 server";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];

    path = [ java ];

    serviceConfig = {
      User = "minecraft";
      Group = "minecraft";
      WorkingDirectory = dataDir;
      Restart = "always";

      # Link the jar from the Nix store and create a default server.properties
      # on first run. Beta servers can't authenticate against Mojang's current
      # login servers, so online-mode must be false.
      ExecStartPre = pkgs.writeShellScript "minecraft-beta-prestart" ''
        ln -sf ${serverJar} ${dataDir}/minecraft_server.jar
        if [ ! -f ${dataDir}/server.properties ]; then
          cat > ${dataDir}/server.properties <<EOF
        server-port=25565
        online-mode=false
        level-name=world
        max-players=20
        motd=Back to beta!
        EOF
        fi
      '';

      ExecStart = "${java}/bin/java -Xmx1024M -Xms512M -jar minecraft_server.jar nogui";
    };
  };

  networking.firewall.allowedTCPPorts = [ 25565 ];
}

