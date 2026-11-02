args@{ config, pkgs, nixpkgs-rev, lib, ... }:
let
  homeDirectory = "/home/hoshino";
  # Clone your configuration to this directory
  nixosConfigDir = homeDirectory + "/.config/nixos";
in
{
  home.username = "hoshino";
  home.homeDirectory = homeDirectory;

  home.stateVersion = "25.11";

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      ls = "eza --git";
      la = "eza --git -al";
      nixos-sync = "nixos-rebuild --sudo --flake ${nixosConfigDir}";
      nixos-edit = "code ${nixosConfigDir}";
      gamma10 = "xgamma -gamma 1.0";
      gamma15 = "xgamma -gamma 1.5";
      gamma20 = "xgamma -gamma 2.0";
      code = "codium";
      nix-repl = "nix repl --expr '{ pkgs = (builtins.getFlake \"nixpkgs\").legacyPackages.${pkgs.stdenv.hostPlatform.system}; }'";
    };

    initContent = ''
      realwhich() {
        readlink -f "$(command -v $1)"
      }
    '';

    sessionVariables = {
      NIXOS_CONFIG_PATH = nixosConfigDir;
      SYSTEM_NIXPKGS = nixpkgs-rev;
    };

    oh-my-zsh = {
      enable = true;
      plugins = [ "git" ];
      theme = "agnoster";
    };
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = "HoshinoTented";
      user.email = "hoshinotented@qq.com";
      user.signingkey = "4CE7D7C97EECB180";
      commit.gpgsign = true;
      pull.rebase = true;
      pager.branch = false;
      pager.stash = false;
      core.quotePath = false;
      alias = {
        cp = "cherry-pick";
        p = "push";
        c = "commit";
        cc = "checkout";
      };

      init.defaultBranch = "master";
    };
  };

  home.packages = with pkgs; [
    # IM
    telegram-desktop mumble
    # network
    flclash
    # gamma on x11
    xgamma
    umu-launcher
    # All jetbrains IDE should be launched from toolbox, see https://github.com/NixOS/nixpkgs/issues/240444
    jetbrains-toolbox
    (pkgs.callPackage ./packages/vscode-pkg.nix {})
    thunderbird vlc
  ];
}
