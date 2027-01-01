self:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.nextdns-exporter;
in
{
  options.services.nextdns-exporter = {
    enable = lib.mkEnableOption "the NextDNS Prometheus exporter";

    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "nextdns-exporter.packages.\${system}.default";
      description = "The nextdns-exporter package.";
    };

    profile = lib.mkOption {
      type = lib.types.str;
      example = "abc123,def456";
      description = "NextDNS profile ID. Separate multiple profiles with commas.";
    };

    apiKeyFile = lib.mkOption {
      type = lib.types.path;
      example = "/run/secrets/nextdns-api-key";
      description = "File that contains the NextDNS API key. The file is not copied to the Nix store.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 9948;
      description = "Port for the metrics listener.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.nextdns-exporter = {
      description = "NextDNS Prometheus exporter";
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];

      environment = {
        NEXTDNS_PROFILE = cfg.profile;
        NEXTDNS_API_KEY_FILE = "%d/api-key";
        METRICS_PORT = toString cfg.port;
      };

      serviceConfig = {
        ExecStart = lib.getExe cfg.package;
        Restart = "on-failure";
        LoadCredential = "api-key:${cfg.apiKeyFile}";

        DynamicUser = true;
        CapabilityBoundingSet = "";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        PrivateUsers = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
        ];
        UMask = "0077";
      };
    };
  };
}
