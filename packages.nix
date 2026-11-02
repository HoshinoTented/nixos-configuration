{ config, pkgs, ... }:
{
  imports = [ ./packages/emacs.nix ];

  programs.firefox.enable = true;
  security.pki.caCertificateBlacklist = [
    # CVE-2026-111943
    "Comodo AAA Services root"
    # https://hg-edge.mozilla.org/projects/nss/rev/26d38a0c3fb81e7fb2acedbaf4c42dd21dce0517
    "emSign ECC Root CA - G3"
    # https://hg-edge.mozilla.org/projects/nss/rev/8159223c48ceeb1273a1915bca95a517294ab0e0
    "emSign Root CA - C1"
    "emSign ECC Root CA - C3"
  ];

  programs.zsh.enable = true;

  # This may require a reboot
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = with pkgs; pinentry-qt;
  };

  services.flatpak.enable = true;
  services.tailscale.enable = true;
  
  # List packages installed in system profile.
  # Only fundamental packages should be installed in this way, for other packages, use user configuration, nix profile or home-manager
  environment.systemPackages = with pkgs; [
    vim wget steam-run
    fastfetch localsend
    p7zip zip unzip
    pciutils usbutils
    jq bubblewrap
    # coreutils replacements
    bat fd eza htop
  ];

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [];

  # OpenTabletDriver
  ## If you use multiple monitor and the mapping is only half screen
  ## you can restart the daemon by `systemctl --user restart opentabletdriver.service`
  ## Also it is recommended to play osu! with X11 instead of Wayland
  hardware.opentabletdriver.enable = true;
  hardware.uinput.enable = true;
  boot.kernelModules = [ "uinput" ];

  fonts.packages = with pkgs; [
    lxgw-wenkai fira-code
    noto-fonts-cjk-sans
    wqy_microhei
  ];

  # fcitx5
  ## This require more configuration on Plasma, see https://wiki.archlinux.org/title/Fcitx5
  ## > Plasma on Wayland requires the input method process to be invoked by KWin.
  ## > To achieve that, quit any running Fcitx 5 process, head to `System Settings > Input & Output > Keyboard > Virtual Keyboard`,
  ## > then select Fcitx 5. 
  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;
    fcitx5.addons = with pkgs; [
      fcitx5-gtk
      qt6Packages.fcitx5-chinese-addons
    ];

    # Due to
    # https://github.com/NixOS/nixpkgs/blame/42f149078c9283622403ff204c3aff1978f4d34f/nixos/modules/i18n/input-method/fcitx5.nix#L145
    # setting `waylandFrontend` to true will cause the lack of fcitx environment variable on x11, so if you need to switch
    # between wayland and x11 you need to set environment variable by your own.
    
    # suppress wayland warning
    # fcitx5.waylandFrontend = true;
  };

  # steam, require allowUnfree
  programs.steam = {
    enable = true;
    protontricks.enable = true;
    localNetworkGameTransfers.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Java
  programs.java = {
    enable = true;
    package = pkgs.zulu25.override {
      enableJavaFX = true;
    };
  };

  # Meowpad
  programs.prismterminal = {
    enable = true;
  };
  
  programs.obs-studio.enable = true;
}
