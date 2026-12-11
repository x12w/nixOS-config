{ inputs, pkgs, ... }:

let
  extra = import ./packages.nix { inherit pkgs; };
in
{
  imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

  programs.partition-manager.enable = true;
  programs.kdeconnect.enable = true;
  programs.chromium.enable = true; # 注册 Plasma Integration 的 Chrome 原生消息宿主
  services.smartd.enable = true;

  # 让 Dolphin 的 kio-snapshot 使用 Snapper 已配置的 ALLOW_USERS。
  services.snapper.configs.root.SYNC_ACL = true;
  services.snapper.configs.home.SYNC_ACL = true;

  nixpkgs.overlays = [
    (_: prev: { gparted = prev.gparted.override { withAllTools = true; }; })
  ];

  home-manager.users.x12w.programs.plasma.configFile."kwinrc" = {
    # 安装 Glass 之前，KWin 实际使用 Breeze 窗框和原生模糊。
    "org.kde.kdecoration2" = {
      library = "org.kde.breeze";
      theme = null;
    };
    Plugins = {
      glassEnabled = false;
      blurEnabled = true;
    };
  };

  environment.systemPackages = with pkgs; [
    # 磁盘、文件系统与硬件诊断
    kdePackages.plasma-disks
    kdePackages.filelight
    kdePackages.isoimagewriter
    kdePackages.kdf
    smartmontools
    nvme-cli
    exfatprogs
    ntfs3g
    usbutils
    pciutils
    parted
    gptfdisk
    e2fsprogs
    xfsprogs
    f2fs-tools
    cryptsetup
    mdadm

    # 快照与备份
    kdePackages.kio-snapshot
    kdePackages.kup
    bup # Kup 的版本化备份后端
    kdePackages.kbackup
    vorta
    borgbackup
    restic

    # 文件、网络与桌面工具
    krename
    kdiff3
    kdePackages.kfind
    krusader
    kdePackages.kcharselect
    extra.kio-gdrive
    kdePackages.krdc
    kdePackages.krfb
    kdePackages.ktorrent
    kdePackages.kjournald
    kdePackages.ksystemlog
    systemdgenie
    kdePackages.kleopatra
    kdePackages.kgpg
    kdePackages.keepsecret
    kdePackages.yakuake
    extra.hash-o-matic
    kdePackages.francis
    kdePackages.ktimer
    kdePackages.kclock

    # 办公、创作与开发
    digikam
    krita
    kdePackages.kdenlive
    haruna
    kdePackages.korganizer
    extra.kregexpeditor
    okteta
    elf-dissector
    kdePackages.kcachegrind
    kdePackages.kdevelop
    kdePackages.kompare
    heaptrack

    (kdePackages.callPackage (inputs.glass + "/nix/package.nix") { })
    (kdePackages.callPackage (inputs.kwin-effects-glass + "/nix/package.nix") { })
  ];

  services.flatpak.packages = [
    "org.kde.kodaskanna"
    "org.kde.kwi"
    "org.kde.optiimage"
    "org.kde.kommit"
  ];
}
