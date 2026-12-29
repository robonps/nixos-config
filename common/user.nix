{pkgs, ...}: {
  imports = [
    ../modules/vscode.nix      # Visual Studio Code
    ../modules/containers/user.nix # Podman container engine
    ../modules/auth/user.nix       # Yubikey support
    ../modules/beets/user.nix      # Music library management with Beets
    ../modules/neovim/user.nix     # Neovim configuration
    ../modules/tmux/user.nix       # Tmux configuration
  ];
  home.username = "robert";
  home.homeDirectory = "/home/robert";

  home.stateVersion = "25.11";

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    signing = {
      key = "~/.ssh/id_ed25519_signing.pub";
      signByDefault = true;
    };

    settings.gpg.format = "ssh";
    settings.user = {
      name = "Robonps";
      email = "robonps@noreply.localhost";
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        IdentityFile = [ "~/.ssh/id_ed25519_sk_rk" ];
        IdentityAgent = "none"; 
      };
    };
  };


  programs.librewolf = {
    enable = true;
    package = pkgs.librewolf-bin;

    profiles.default = {
      id = 0;
      name = "default";
      isDefault = true;

      settings = {
        # Sidebar
        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = true;

        # Privacy
        "privacy.sanitize.sanitizeOnShutdown" = true;
        # You MUST explicitly turn these off, or LibreWolf's defaults will wipe them
        "privacy.clearOnShutdown.history" = false;
        "privacy.clearOnShutdown.cache" = false;
        "privacy.clearOnShutdown.downloads" = false;
        "privacy.clearOnShutdown.formData" = false;
        "privacy.clearOnShutdown.offlineApps" = false;
        "privacy.clearOnShutdown.sessions" = false;
        "privacy.clearOnShutdown.siteSettings" = false;

        # Force Websites to Dark Mode (Overrides privacy settings)
        "layout.css.prefers-color-scheme.content-override" = 0; # 0 = Dark, 1 = Light, 2 = System

        # Make the Browser UI Dark
        "ui.systemUsesDarkTheme" = 1;
        "browser.theme.content-theme" = 0;
        "browser.in-content.dark-mode" = true;

        # Startup
        "browser.startup.page" = 3;
        "browser.sessionstore.restore_on_demand" = true;
        "network.captive-portal-service.enabled" = false;
      };
    };

    policies = {
      ExtensionSettings = {
        # Bitwarden
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
          installation_mode = "force_installed";
          incognito = "spanning";
        };

        # Dark Reader
        "addon@darkreader.org" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi";
          installation_mode = "force_installed";
          incognito = "spanning";
        };

        # SponsorBlock
        "sponsorBlocker@ajay.app" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/sponsorblock/latest.xpi";
          installation_mode = "force_installed";
        };

        # Return YouTube Dislike
        "{762f9885-5a13-4abd-9c77-433dcd38b8fd}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/return-youtube-dislikes/latest.xpi";
          installation_mode = "force_installed";
        };

        # Hide YouTube Shorts
        "{88ebde3a-4581-4c6b-8019-2a05a9e3e938}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/hide-youtube-shorts/latest.xpi";
          installation_mode = "force_installed";
        };

        # ProtonVPN Browser Extension
        "vpn@proton.ch" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/proton-vpn-firefox-extension/latest.xpi";
          installation_mode = "force_installed";
          incognito = "spanning";
        };
      };
    };
  };

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting # Disable the "Welcome to Fish" message
    '';

    # Simple Aliases
    shellAliases = {
      l = "eza -lh --icons --git -a"; # Use 'eza' instead of 'ls' (install eza package!)
      lt = "eza --tree --level=2 --long --icons --git";
      v = "nvim";
      ".." = "cd ..";
    };
  };

  services.syncthing.enable = true;

  services.easyeffects = {
    enable = true;
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    setSessionVariables = true;
  };

  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "text/html" = "librewolf.desktop";
      "x-scheme-handler/http" = "librewolf.desktop";
      "x-scheme-handler/https" = "librewolf.desktop";
    };
  };

  home.packages = with pkgs; [
    # GUI Apps
    orca-slicer
    proton-vpn
    #onlyoffice-desktopeditors
    mission-center
    celluloid # Video Player
    loupe # Image Viewer
    tor-browser
    strawberry
    protonmail-bridge-gui
    thunderbird
    sqlitebrowser # SQLite GUI
    freecad
    deezer-desktop
    obsidian
    brave
    chatgpt

    # Comms
    vesktop

    # Terminal Utils
    fastfetch
    eza # ls alternative that is aliased in fish
    killall
    ffmpeg
    yt-dlp # YouTube downloader
    sqlite # SQLite CLI
    dnsutils
    wget
    btop
    ollama
    tailscale

    # Other Utils
    easyeffects
  ];

  # enable direnv and nix-direnv for automatic environment variable management
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
