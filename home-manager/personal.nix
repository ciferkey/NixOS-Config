# This is your home-manager configuration file
# Use this to configure your home environment (it replaces ~/.config/nixpkgs/home.nix)
{
  inputs,
  outputs,
  lib,
  config,
  pkgs,
  ...
}: let
  borgbase-mcp-headers = pkgs.writeShellScript "borgbase-mcp-headers" ''
    ${lib.getExe pkgs.jq} -n --rawfile t ${config.age.secrets.borgbase-api-token.path} \
      '{Authorization: "Bearer \($t | rtrimstr("\n"))"}'
  '';
in {
  # You can import other home-manager modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/home-manager):
    # outputs.homeManagerModules.example

    # Or modules exported from other flakes (such as nix-colors):
    # inputs.nix-colors.homeManagerModules.default

    # You can also split up your configuration and import pieces of it here:
    # ./nvim.nix
  ];

  nixpkgs.overlays = [outputs.overlays.tg];

  age.secrets.borgbase-api-token.rekeyFile = ./secrets/borgbase_api_token.age;

  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    appimage-run
    ente-auth
    feishin
    forgejo-cli
    freetube
    jellyfin-media-player
    #libreoffice-qt-fresh
    mangohud
    obsidian
    picard
    pocket-casts
    jetbrains-toolbox
    rocmPackages.rocm-smi
    signal-desktop
    sone
    tg
    vesktop

    android-studio
    jdk17

    wl-clipboard
  ];

  home = {
    username = "ciferkey";
    homeDirectory = "/home/ciferkey";
    sessionPath = ["$HOME/.local/share/JetBrains/Toolbox/scripts"]; # Toolbox IDE launchers
  };

  programs.chromium = {
    enable = true;
  };

  programs.element-desktop = {
    enable = true;
  };

  programs.firefox = {
    enable = true;
    profiles.default = {
      settings = {
        "media.ffmpeg.vaapi.enabled" = "true";
        "extensions.formautofill.creditCards.enabled" = false; # Disable credit card autofill, so I can use bitwarden instead.

        "browser.startup.page" = 3; # Restore previous session

        "browser.newtabpage.enabled" = false;
        "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
        "browser.newtabpage.activity-stream.feeds.topsites" = false;
        "browser.newtabpage.activity-stream.showSearch" = false;

        "browser.contentblocking.category" = "strict";
        "dom.security.https_only_mode" = true;
        "dom.security.https_only_mode_ever_enabled" = true;
        "privacy.donottrackheader.enabled" = true;

        "sidebar.verticalTabs" = true;

        "browser.tabs.warnOnOpen" = false;
        "browser.download.useDownloadDir" = false;
        "general.autoScroll" = true;
        "media.eme.enabled" = true;
        "extensions.activeThemeID" = "firefox-compact-dark@mozilla.org";
      };
    };
    nativeMessagingHosts = [
      pkgs.kdePackages.plasma-browser-integration
    ];
    package = pkgs.firefox.override {
      cfg = {
        speechSynthesisSupport = true;
      };
    };
    # Pin pre-26.05 default path; remove on a fresh stateVersion >= 26.05 install.
    configPath = ".mozilla/firefox";
  };

  programs.mcp = {
    servers.borgbase = {
      url = "https://api.borgbase.com/mcp";
      headersHelper = "${borgbase-mcp-headers}"; # Claude Code-only key; mcp-proxy can't speak 2026-07-28
      enabled = true;
    };
    servers.tangled = {
      command = lib.getExe pkgs.tgmcp;
      enabled = true;
    };
  };

  programs.opencode = {
    enable = true;
    package = pkgs.opencode;
    enableMcpIntegration = true;
    extraPackages = [
      pkgs.basedpyright
      pkgs.jdt-language-server
      pkgs.nixd
      pkgs.nixfmt
      pkgs.ruff
      pkgs.rustfmt
    ];
    settings = {
      lsp = true; # https://github.com/anomalyco/opencode/issues/23566
      formatter = true;
      plugin = [
        "@tickernelz/opencode-mem@latest"
        "oh-my-opencode-slim@latest"
      ];
      agent = {
        explore.disable = true;
        general.disable = true;
      };
    };
    cli = {
      theme.name = "zenburn";
      plugins = ["oh-my-opencode-slim"];
    };
  };

  # opencode reads OPENCODE_EXPERIMENTAL_* from the process environment, not its
  # config file (opencode.json has no `env` field, unlike claude-code's settings),
  # and the upstream `programs.opencode` home-manager module exposes no env option
  # nor wraps the binary with --set. So this must come from the shell environment;
  # set globally until a scoped mechanism (shell wrapper / upstream env option) exists.
  home.sessionVariables.OPENCODE_EXPERIMENTAL_BACKGROUND_SUBAGENTS = "true";

  xdg.configFile."opencode/oh-my-opencode-slim.jsonc".source = ./oh-my-opencode-slim.jsonc;

  programs.vicinae = {
    enable = true;
    systemd.enable = true;
  };

  programs.vscode.enable = true;

  programs.zed-editor = {
    enable = true;
    extensions = [
      "OpenCode"
      "zedburn"
    ];
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  services.udiskie.enable = true; # Auto mount usb drives
}
