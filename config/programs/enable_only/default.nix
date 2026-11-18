{ pkgs, inputs, ... }:

{
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    google-chrome
    wpsoffice-cn
    coremail
    vscode
    fastfetch
    blueman
    nvtopPackages.full
    wineWow64Packages.stagingFull
    winetricks
    zip
    unzip
    docker-compose
    distrobox
    direnv
    nil
    btrfs-progs # 核心工具 (通常已内置)
    btdu # Btrfs 磁盘空间分析器 (非常牛，能看到压缩后的真实占用)
    btrfs-assistant # 图形化管理界面 (如果你想要 GUI 控制 Snapper)
    snapper
    fish
    niri
    # hyprland
    gocryptfs # 速度快，资源占用低
    # encfs    # 不推荐：除非你要兼容老旧设备，其安全性已有争议
    kdePackages.plasma-vault
    plasma-panel-colorizer
    quota # 磁盘配额监视器依赖
    fontconfig
    inputs.ghostty.packages.${pkgs.stdenv.hostPlatform.system}.default
    ueberzugpp
    fd
    _7zz
    binutils
    coreutils-full
    file
    winboat
    gparted
    nmap
    bind
    karousel
    kwin4-effect-geometry-change
    kdePackages.qttools
    kdePackages.kcalc
    psmisc
    unrar

    # --- kvm ---
    spice-gtk # 增强剪贴板共享和屏幕缩放
    virt-viewer # 远程查看器
    bridge-utils # 桥接网络工具

    # --- Rust ---
    rustc
    cargo
    rust-analyzer
    rustfmt
    clippy

    # --- Haskell ---
    ghc
    stack

    # --- C/C++ ---
    gcc
    gdb
    cmake
    gnumake
    clang
    clang-tools

    # --- Java ---
    jdk
    maven
    jdk8
    jdk17
    jdk21

    # --- Go ---
    go
    gopls

    # --- Zig ---
    zig

    # --- TypeScript/JavaScript ---
    nodejs
    typescript # 提供 tsc：类型检查、编译
    tsx # 方便直接运行 .ts 文件

    # --- Python ---
    python3
    python3Packages.pip
    python3Packages.black
    conda
    uv
  ];

  # 启用 virt-manager 图形界面
  programs.virt-manager.enable = true;

  programs.zsh.enable = true;

  programs.fish.enable = true;

  programs.easyconnect.enable = true;
}
