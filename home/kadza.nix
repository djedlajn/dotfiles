{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
{
  imports = [
    # Shell & Prompt
    ../modules/shell.nix
    ../modules/starship.nix

    # Terminal & Tools
    ../modules/ghostty.nix
    ../modules/fzf.nix
    ../modules/atuin.nix
    ../modules/zellij.nix
    ../modules/tmux.nix
    ../modules/bat.nix
    ../modules/bottom.nix
    ../modules/fastfetch.nix
    ../modules/eza.nix
    ../modules/ripgrep.nix
    ../modules/zoxide.nix
    ../modules/yazi.nix
    ../modules/direnv.nix

    # Git
    ../modules/git.nix
    ../modules/lazygit.nix
    ../modules/gh.nix
    ../modules/jujutsu.nix

    # Sync
    ../modules/syncthing.nix

    # Scheduled jobs
    ../modules/launchd.nix

    # AI sandboxes
    ../modules/boat

    # Work
    ../modules/xsolis.nix

    # Security & SSH
    ../modules/bitwarden.nix
    ../modules/secretspec.nix
    ../modules/sops.nix
    ../modules/ssh.nix
  ];

  home.packages = with pkgs; [
    # ─────────────────────────────────────────────────────────────
    # Core CLI (modern replacements)
    # ─────────────────────────────────────────────────────────────
    fd # find replacement
    jq # JSON processor
    yq # YAML/TOML processor
    sd # sed replacement
    choose # cut/awk replacement
    curl # HTTP client
    wget # HTTP client
    aria2 # Download manager

    # ─────────────────────────────────────────────────────────────
    # Task runners & automation
    # ─────────────────────────────────────────────────────────────
    just # Command runner (better Make)
    watchexec # Watch files, run commands
    navi # Interactive cheatsheets
    gnumake # GNU Make

    # ─────────────────────────────────────────────────────────────
    # System monitoring
    # ─────────────────────────────────────────────────────────────
    procs # Modern ps
    dust # Modern du
    duf # Modern df
    bandwhich # Network monitor by process

    # ─────────────────────────────────────────────────────────────
    # Development tools
    # ─────────────────────────────────────────────────────────────
    pre-commit # Git hooks
    television # Fuzzy finder TUI (tv)
    difftastic # Structural diff
    tokei # Code statistics
    hyperfine # Benchmarking
    dive # Docker image explorer
    mkcert # Local TLS certs
    graphviz # Graph visualization
    herdr # TUI agent multiplexer (nixpkgs build, cached; the upstream flake built from source on every bump)
    # nixpkgs trails the official tap by about one patch release; the wrapper
    # disables opencode's self-updater, so it moves with `nup` like the rest.
    opencode # AI coding agent

    # ─────────────────────────────────────────────────────────────
    # Nix tools
    # ─────────────────────────────────────────────────────────────
    nvd # Nix version diff
    nix-tree # Visualize nix dependencies
    devenv # Per-project dev environments and services (devenv.sh)

    # ─────────────────────────────────────────────────────────────
    # Formatters & Linters
    # ─────────────────────────────────────────────────────────────
    stylua # Lua formatter
    shfmt # Shell formatter
    shellcheck # Shell linter
    nixfmt # Nix formatter

    # ─────────────────────────────────────────────────────────────
    # Cloud & Infrastructure
    # ─────────────────────────────────────────────────────────────
    awscli2 # AWS CLI v2
    aws-nuke # AWS resource cleanup
    ssm-session-manager-plugin # AWS SSM session plugin (used by aws cli)
    # cloud-nuke   # Multi-cloud cleanup (if needed)
    packer # Image builder

    # Kubernetes
    kubectl # K8s CLI
    kubernetes-helm # Helm
    k9s # K8s TUI
    stern # Multi-pod log tailing
    kubectx # Context switching

    # ─────────────────────────────────────────────────────────────
    # Languages & Runtimes
    # ─────────────────────────────────────────────────────────────
    # Java (single default version - use mise for switching)
    # Multiple JDK versions conflict in home.packages
    # Use: mise use java@17 / mise use java@11 / mise use java@8
    zulu17 # Default Java (LTS)
    maven # Java build tool

    # JavaScript/Node
    nodejs_24 # Node.js (includes corepack)
    pnpm
    yarn # Classic 1.x
    wrangler # Cloudflare Workers CLI
    bun # oh-my-pi needs >= 1.3.14

    # Python
    uv # Fast Python package manager
    python3

    # Elixir/Erlang
    beam.packages.erlang_27.elixir_1_18
    beam.packages.erlang_27.erlang
    elixir-ls

    # Go (already in system packages)
    # Rust toolchain is in system packages via rust-overlay; these replace
    # the cargo-installed copies from the old rustup setup.
    cargo-audit
    cargo-deny
    cargo-vet
    cargo-tauri

    cocoapods # iOS dependency manager
    tree-sitter # Parser generator

    # ─────────────────────────────────────────────────────────────
    # HTTP & Network
    # ─────────────────────────────────────────────────────────────
    xh # Modern curl (httpie-like)
    doggo # DNS client
    dnsmasq # DNS/DHCP server
    cloudflared # Cloudflare Tunnel client

    # ─────────────────────────────────────────────────────────────
    # Text & Data processing
    # ─────────────────────────────────────────────────────────────
    glow # Markdown renderer
    hexyl # Hex viewer
    miller # CSV/JSON/etc processor

    # ─────────────────────────────────────────────────────────────
    # Security & Cryptography
    # ─────────────────────────────────────────────────────────────
    bitwarden-cli # Password manager CLI (desktop app via homebrew for SSH agent)
    minisign # Modern code/release signing (Ed25519, simpler than GPG)

    # ─────────────────────────────────────────────────────────────
    # Documentation
    # ─────────────────────────────────────────────────────────────
    tealdeer # Fast tldr client

    # ─────────────────────────────────────────────────────────────
    # Misc utilities
    # ─────────────────────────────────────────────────────────────
    ouch # Universal compress/decompress
    trippy # Network diagnostics TUI
    vivid # LS_COLORS generator
    silicon # Code screenshots
    asciinema # Terminal recording
    cmatrix # Matrix screensaver
    rclone # Cloud sync
    mise # Version manager (polyglot)

  ];

  # Claude Code - declarative, from sadjow/claude-code-nix (updated hourly
  # from Anthropic's releases, cached at claude-code.cachix.org; the wrapper
  # sets DISABLE_AUTOUPDATER=1 since the store path is read-only). Update
  # with `nfu` like everything else. Runtime state (~/.claude.json, ~/.claude)
  # stays unmanaged on purpose - Claude rewrites those files itself.
  programs.claude-code = {
    enable = true;
    package = inputs.claude-code-nix.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
  };

  # Codex CLI - declarative, from sadjow/codex-cli-nix (same author and setup
  # as claude-code above: updated hourly from OpenAI's releases, cached at
  # codex-cli.cachix.org, native Rust binary). Update with `nfu` like
  # everything else. Runtime state (~/.codex: config.toml, auth.json, ...)
  # stays unmanaged on purpose - Codex rewrites those files itself.
  programs.codex = {
    enable = true;
    package = inputs.codex-cli-nix.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };

  # nh's scheduled clean only prunes old home-manager generations (--no-gc).
  # Determinate Nixd already collects store garbage, and its docs advise
  # against running a second collector on a timer.
  programs.nh = {
    enable = true;
    darwinFlake = "${config.home.homeDirectory}/.config/nix";
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep 3 --keep-since 7d --no-gc";
    };
  };

  # macOS saves screenshots here (system.defaults.screencapture.location in
  # modules/macos.nix) but silently drops them if the folder doesn't exist.
  home.activation.screenshotsDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/Pictures/Screenshots"
  '';

  home.stateVersion = "25.05";
}
