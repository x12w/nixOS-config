# NVIDIA 驱动修复说明

> 记录驱动/内核升级后遇到的构建失败及对应修复，便于日后 Debug 后回溯修改。

## 2026-12-07 移除 GPIO 编译补丁

主机使用 CachyOS `7.3.5-cachyos-lto` 和 NVIDIA `615.78.08`。原始驱动源码已编出 `nvidia`、`nvidia-drm`、`nvidia-modeset`、`nvidia-uvm` 和 `nvidia-peermem`，五个模块的 `vermagic` 均匹配该内核。配置直接选用 `config.boot.kernelPackages.nvidiaPackages.latest` 的开放模块。Mesa 由 NixOS 图形模块提供。

驱动或内核升级后，可单独构建主机选用的模块进行验证。

```bash
nix build --no-link .#nixosConfigurations.x12w-nix.config.hardware.nvidia.package.open
```

## NVIDIA 610.57.04 与 Linux 7.2.0 的历史记录

### 现象

系统更新时构建失败，报错如下：

```
error: Cannot build '/nix/store/...-nvidia-open-610.57.04-7.2.0.drv'.
Reason: builder failed with exit code 2.
...
common/inc/nv-linux.h:1737:51: error: passing 'const struct gpio_device *' to
parameter of type 'struct gpio_device *' discards qualifiers
[-Werror,-Wincompatible-pointer-types-discards-qualifiers]
```

### 根因

- 运行组合：`7.1.6-cachyos-lto` + nvidia-open `610.43.03`（正常）。
- 升级后组合：内核 **`7.2.0-cachyos-bore-lto`** + nvidia-open **`610.57.04`**（失败）。
- NVIDIA 610.57.04 的 GPIO 兼容代码将 `const struct gpio_device *` 传给接受
  `struct gpio_device *` 的接口。Clang 将丢弃 `const` 限定符的警告当作错误，模块编译失败。

### 当时使用的临时补丁

参照 Gentoo [nvidia-drivers-610.57.04 补丁][gentoo] 的做法，为 open 内核模块
追加 `-Wno-error=incompatible-pointer-types-discards-qualifiers`，把该警告从
error 降级为普通 warning：

```nix
package = let
  nvidiaPkgs = config.boot.kernelPackages.nvidiaPackages;
in
nvidiaPkgs.latest
// {
  # open 是 passthru 属性，overrideAttrs 不会重建它，需用 // 显式替换。
  open = nvidiaPkgs.latest.open.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      sed -i 's/-Wno-error/& -Wno-error=incompatible-pointer-types-discards-qualifiers/' kernel-open/Kbuild
    '';
  });
};
```

### 为什么这样改（Debug 要点）

1. **用 `//` 而不是 `overrideAttrs`**：`nvidiaPackages.latest.open` 是
   passthru 属性，`overrideAttrs` 只改 derivation 本身、不重建 passthru，
   直接 override 顶层 attr 会被 passthru 覆盖回去（drv 不变，修复无效）。
   必须 `latest // { open = ... }` 替换。
2. **Kbuild 里已有 `-Wno-error`**（`kernel-open/Kbuild`），sed 把它扩为
   `-Wno-error=incompatible-pointer-types-discards-qualifiers` 即可命中。
3. 当时主机通过 `pkgs.linuxPackagesFor cachyos-kernel` 组装内核包集，NVIDIA
   驱动来自主 nixpkgs，因此临时补丁加在该包集的 `nvidiaPackages.latest.open` 上。

### 上游参考

- Gentoo 补丁：<https://gitweb.geodns.gentoo.org/repo/sync/gentoo.git/commit/?id=2da03430470543dfaf7f233c93661eedc2dcf44c>
- NVIDIA 官方源码：<https://github.com/NVIDIA/open-gpu-kernel-modules>（`kernel-open/common/inc/nv-linux.h`）

[gentoo]: https://gitweb.geodns.gentoo.org/repo/sync/gentoo.git/commit/?id=2da03430470543dfaf7f233c93661eedc2dcf44c
