{
  config,
  pkgs,
  lib,
  ...
}:
{
  users.users."irendy" = {
    isNormalUser = true;
    description = "irendy";
    shell = pkgs.zsh;
    useDefaultShell = false;
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "plugdev"
      "dialout"
      "jellyfin"
      "kvm"
      "render"
      "video"
      "libvirtd"
    ];
    packages = with pkgs; [
      fastfetch # general
      usbutils
      pciutils
      btop-cuda
      htop
      file
      ffmpeg
      jq
      libxml2
      prettier
      nixfmt
      carapace
      taplo
      stylua
      fd
      tmux
      zellij
      lazygit
      ranger
      bc
      qbittorrent
      # emacs-git
      emacs
      librewolf
      chromium
      jellyfin
      jellyfin-web
      jellyfin-ffmpeg
      jellyfin-desktop
      arion
      docker-client
      docker-compose
      # ollama-cuda
      # dsh
      fish # shell
      elvish
      bat
      dust
      fzf
      ripgrep
      zoxide
      eza
      resvg
      imagemagick
      pastel
      kitty # terminal
      foot
      alacritty
      poppler-utils
      peazip # archive
      zip
      unzip
      rar
      unrar
      sqlite
      sqlitebrowser
      csvlens
      visidata
      tabularis
      bluetui # bluetooth
      wineWow64Packages.stable
      appimage-run
      wl-clipboard
      wifitui # network
      wireshark
      nmap
      zenmap
      dig
      rustscan
      arp-scan
      netscanner
      urlscan
      hashcat # secure
      john
      qemu # virtual
      gimp # image
      inkscape
      zig # dev
      gnumake
      xmake
      cmake
      ninja
      uiua
      gfortran
      lua
      nodejs
      go
      dotnet-sdk
      cyberchef
      openssl
      hexyl
      just
      racket
      # cargo
      # rustc
      # rustfmt
      # rust-analyzer
      # clippy
      rustup
      go
      jdk
      uv
      ruff
      ruby
      uiua
      (octaveFull.withPackages (
        ps: with ps; [
          symbolic
          signal
          control
          image
        ]
      ))
      (cutter.withPlugins (
        ps: with ps; [
          jsdec
          rz-ghidra
          sigdb
        ]
      ))
      (python314.withPackages (
        python-pkgs: with python-pkgs; [
          pydantic
          fastapi
          pandas
          tabulate
          openpyxl
          xlrd
          pyyaml
          pydantic
          requests
          httpx
          aiohttp
          beautifulsoup4
          lxml
          playwright
          django
          flask
          numpy
          sympy
          scipy
          matplotlib
          tkinter
          numba
          # modelscope
          rich
          click
          tqdm
          loguru
        ]
      ))
      haskellPackages.ghc
      haskellPackages.cabal-install
      haskellPackages.haskell-language-server
      (ghidra.withExtensions (
        p: with p; [
          ret-sync
          findcrypt
        ]
      )) # reverse
      anki-bin
      (qgis.override {
        extraPythonPackages = ps: [
          ps.pyproj
          ps.timezonefinder
          ps.skyfield
          ps.defusedxml
        ];
      })
      stellarium
      goldendict-ng
      hledger # finance
      hledger-ui
      hledger-web
      android-tools # android
      scrcpy
      aapt
      apktool
      apksigner
      jadx

      # overlays
      bilibili-video-downloader
      ncmdump
      ncmdump-go
      # onair # SDR receiver (package in pkgs/onair)
    ];
  };

  networking.hosts = {
    "192.168.0.104" = [
      "centerm"
      "centerm1"
    ];
    "192.168.0.184" = [
      "legion_irx8"
      "legion_y9000p_irx8"
      "legion_y9000p"
      "legion"
    ];
    "192.168.0.196" = [
      "thinkpad_x230"
      "tpx230"
      "thinkpad"
    ];
    "100.105.19.33" = [
      "legion_tailscale"
    ];
    "100.70.63.92" = [
      "centerm_tailscale"
    ];
    "100.103.22.118" = [
      "thinkpad_x230_tailscale"
    ];
  };
  services.flatpak.enable = true;
  services.jellyfin = {
    enable = true;
    openFirewall = true;
  };

  services.tailscale = {
    enable = true;
    openFirewall = true;
  };
  networking.nftables.enable = true;
  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  # services.ollama.package = pkgs.ollma-cuda;
  programs.firefox.enable = true;
  programs.steam.enable = true;
  programs.gamemode.enable = true;
  programs.virt-manager.enable = true;
  programs.clash-verge = {
    enable = true;
    tunMode = true;
    serviceMode = true;
    group = "users";
    package = pkgs.clash-verge-rev;
  };
  programs.appimage.enable = true;
  programs.appimage.binfmt = true;
  programs.appimage.package = pkgs.appimage-run.override {
    extraPkgs = pkgs: [
      pkgs.icu
      pkgs.libxcrypt-legacy
    ];
  };

  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    ohMyZsh = {
      enable = true;
      plugins = [
        "sudo"
        "git"
        "zoxide"
        "fzf"
        "eza"
        "extract"
      ];
      theme = "fishy";
    };
    shellAliases = {
      cls = "clear";
      ls = "eza";
      lgens = "sudo nix-env --list-generations --profile /nix/var/nix/profiles/system";
      delgens = "sudo nix-env --delete-generations --profile /nix/var/nix/profiles/system";
    };
    shellInit = ''
      export RUSTUP_DIST_SERVER="https://rsproxy.cn"
      export RUSTUP_UPDATE_ROOT="https://rsproxy.cn/rustup"
      export GO111MODULE=on
      export GOPROXY=https://goproxy.cn
      EDITOR='hx'
      function y() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
          builtin cd -- "$cwd"
        fi
        rm -f -- "$tmp"
      }
    '';
    interactiveShellInit = ''
      export PATH="$HOME/.npm-global/bin:$PATH"
      export PATH="$HOME/.local/bin:$PATH"
      export PATH="$HOME/go/bin:$PATH"
    '';
  };
  programs.yazi = {
    enable = true;
    # baidupcs-go on PATH for the baidu plugin, whatever shell yazi is started from
    package = pkgs.yazi.override { extraPackages = [ pkgs.baidupcs-go ]; };
    plugins = {
      inherit (pkgs.yaziPlugins) mount lazygit;
      baidu = ../../pkgs/yazi/plugins/baidu.yazi;
    };
    settings = import ../../pkgs/yazi/settings.nix;
  };
  programs.localsend = {
    enable = true;
    openFirewall = true;
  };
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      libgbm
      libglvnd
      libdrm
      libpng
      libpulseaudio
      libGL
      libSM
      libICE
      libxcb
      libxcb-util
      libxcb-wm
      libxcb-image
      libxcb-keysyms
      libxcb-render-util
      libx11
      libxext
      libxrender
      libxfixes
      libxtst
      libxcomposite
      libxdamage
      libxinerama
      libxshmfence
      libxkbcommon
      libxcursor
      libxi
      mesa
      fontconfig
      freetype
      glfw
      glib
      stdenv.cc.cc.lib
    ];
  };
  virtualisation = {
    docker.enable = false;
    spiceUSBRedirection.enable = true;
    podman = {
      enable = true;
      dockerSocket.enable = true;
    };
    libvirtd = {
      enable = true;
      qemu.vhostUserPackages = with pkgs; [ virtiofsd ];
    };
  };

  environment.etc."containers/registries.conf".text = lib.mkForce ''
    unqualified-search-registries = ["docker.io"]

    [[registry]]
    prefix = "docker.io"
    location = "docker.io"

    [[registry.mirror]]
    location = "docker.xuanyuan.me"

    [[registry.mirror]]
    location = "docker.1ms.run"
  '';
  systemd.tmpfiles.rules = [
    "L+ /var/lib/qemu/firmware - - - - ${pkgs.qemu}/share/qemu/firmware"
  ];
}
