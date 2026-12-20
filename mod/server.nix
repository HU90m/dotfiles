{
  pkgs,
  nixpkgs,
  ...
}: {
  nix.settings = {
    trusted-users = ["root" "@wheel"];
    experimental-features = ["nix-command" "flakes"];
  };

  nix.registry.nixpkgs.flake = nixpkgs;

  nixpkgs.config.allowUnfree = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  time.timeZone = "Europe/London";
  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };
  console.keyMap = "uk";

  environment.systemPackages = with pkgs; [
    neovim
    neovim-remote
    nushell
    git
    jj
    gnupg
    rsync
    ripgrep
    fd
    btop
    brightnessctl
    ffmpeg
  ];

  users.users.hugom = {
    description = "Hugo McNally";
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
      "nextcloud"
      "syncthing"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC+YMaWXPE7CV3lOkBHX9XgUlh7j6+g3rY38GbaR85tbzIqqEY9Q0Os7oM9oXEhYR8qp0inaEIn6Qygnvx1/uvtec1EWauJyB68cVHmUViB6z5NIVupAY/qhTGm2pItLX6Lqq/FTBmHmJkIk/k3qvVHwN+yzU/JW43M0+vBDcD+G085JDi4l87lshijPCXtf12gnE7JmLBKd4k13Se2f1ezKGJivdxUZJRhGuRSRA9bUlaeWLJkizMWTYB33XcziBER1ncNg7ngL5IG6cDomb6MZs6ryt7yfJbeGaOVzarRGc3v0dpmPxlB9RcHZo9oKPjz+4WpifpKIHX8cM82ZXKWi8JBh27Gx5fBFyz3qAYXXBfHpTfME9zsDwtlfxdwTakzTHkoChKv2qUGevdQ0woFCN3SGSMxXDTel5ufYgISAkuW9ZSUJbLUtI/KoQVk5T0OrZCMMftZb/V+v8mwoI1cRz3DiY5EvSI5f3yFS9nzu+jXUzJ/0mjwb5GpFa3pdqtG8TSMp1ZpeNkhNGuNRVFd/DfS0GYL7Z3TWbjcdvZLLNIoTjlUe5V/90ra3PAjcibsDfFqPtmwDQr5UbuvSPZ0ShrqgcWohUsw2G6K3XM+lWwLIw21lgJBe8JQ4cHnMoMC2BmgZgq/YUR4LZHZRPrX7nvfnKy/b8jkvBdDBjxH8Q== cardno:12_041_936"
    ];
  };

  networking.networkmanager.enable = true;
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      22000 # sync
    ];
    allowedUDPPorts = [
      22000 # sync
      21027 # sync discovery
    ];
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "hugo.mcnally+acme@gmail.com";
  };

  services = {
    openssh = {
      enable = true;
      ports = [9543];
      settings = {
        X11Forwarding = false;
        PermitRootLogin = "no";
        PasswordAuthentication = false;
      };
      openFirewall = true;
    };

    fail2ban = {
      enable = true;
      maxretry = 10;
      bantime = "8m";
    };

    syncthing = {
      enable = true;
      guiAddress = "127.0.0.1:8384";
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?
}
