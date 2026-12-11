{
  description = "x12w's nixos configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    daeuniverse.url = "github:daeuniverse/flake.nix";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    catppuccin.url = "github:catppuccin/nix";
    nur.url = "github:nix-community/NUR";

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dgop = {
      url = "github:AvengeMedia/dgop";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/v0.8.0";

    # 用主机的 Qt 和 KWin 构建这两个原生插件。
    glass = {
      url = "github:4v3ngR/Glass";
      flake = false;
    };
    kwin-effects-glass = {
      url = "github:4v3ngR/kwin-effects-glass/20261016-6.8.0-support";
      flake = false;
    };

    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    easyconnect.url = "github:x12w/SCUT_easyconnect_nix/main";

    baidunetdisk.url = "github:x12w/baidunetdisk-nix/main";

    sops-nix.url = "github:Mic92/sops-nix";

    codex-app = {
      url = "github:x12w/codex-app-nix/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deepseek-harness = {
      url = "github:x12w/deepseek-harness-nix/codex/nix-packaging";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nekoims = {
      url = "github:x12w/NekoIMS-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    coremail.url = "github:x12w/SCUT-coremail-nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      catppuccin,
      nur,
      niri,
      dms,
      dgop,
      nixvim,
      plasma-manager,
      nix-cachyos-kernel,
      easyconnect,
      baidunetdisk,
      codex-app,
      coremail,
      ...
    }@inputs:
    {

      nixosConfigurations.x12w-nix = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          # 关联现有的配置文件
          ./flake/x12w-nix
        ];
      };

      packages.x86_64-linux.installer =
        (nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./flake/installer
          ];
        }).config.system.build.isoImage;

    };
}
