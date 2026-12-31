{ vars, ... }:
{

  imports = [ ./packages.nix ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };

  nixpkgs.config.allowUnfree = true;

  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 5;
    };
    efi.canTouchEfiVariables = true;
    timeout = 10;
  };

  fileSystems."/".options = [ "noatime" ];

  users.groups.${vars.users.sam.username} = { };

  users.users.${vars.users.sam.username} = {
    isNormalUser = true;
    group = "${vars.users.sam.username}";
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    hashedPassword = vars.users.sam.hashedPassword;
    openssh.authorizedKeys.keys = [ vars.users.sam.macbookPublicKey ];
  };

  services.openssh = {
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
    };
    openFirewall = true;
  };

  services.fstrim.enable = true;

  networking = {
    networkmanager.enable = true;
    firewall.enable = true;
  };

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
}
