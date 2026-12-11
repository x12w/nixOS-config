# NixOS 系统从零构建指南 (x12w-nix)

本指南旨在指导如何从零开始使用此配置重建系统 。该配置基于 **NixOS main** 分支，集成了 **KDE Plasma 6** 、**NVIDIA 显卡驱动** 、**开发工具链** 以及 **Catppuccin** 个性化主题 。

DeepSeek Harness Linux 桌面版由[独立 fork](https://github.com/x12w/deepseek-harness-nix/tree/codex/nix-packaging/nix)构建，本仓库仅引用其 flake 并声明安装。

## 1. 基础环境准备

在正式应用此配置前，需先在初始安装的系统中开启必要特性并加速下载。

### 启用 Flakes 与设置主机名

编辑临时生成的 `/etc/nixos/configuration.nix`，确保包含以下关键设置：

* 
**主机名**：`networking.hostName = "x12w-nix";` 


* 
**特性开关**：`nix.settings.experimental-features = [ "nix-command" "flakes" ];` 



### 配置国内镜像源

为了加快构建速度，建议加入以下二进制缓存服务器 ：

```nix
nix.settings.substituters = lib.mkForce [
  "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
  "https://mirrors.ustc.edu.cn/nix-channels/store"
  "https://cache.nixos.org"
];

```

---

## 2. 配置文件迁移

将你的自定义配置文件拷贝到 `/etc/nixos/` 目录：

1. 
**保留**本地自动生成的 `hardware-configuration.nix`（因为它包含特定机器的挂载点和硬件 UUID） 。


2. 
**复制**此仓库中的 `configuration.nix`、`flake.nix` 等其他所有文件到 `/etc/nixos/` 。



---

## 3. 解决已知构建报错

在执行 `nixos-rebuild` 之前，必须手动处理以下两个环节，否则构建会失败：

### A. Windows 字体预加载 (版权避让)

由于版权原因，Windows 字体不通过 Git 跟踪，也不从网络下载 。

1. 将本地字体存放至config/fonts/windows_fonts目录下并创建git存储库，在主仓库创建.gitignore文件:config/fonts/windows_fonts来屏蔽此仓库
2. 执行nix flake update更新flake


### B. VSCode 插件认证问题

由于 VSCode 部分扩展在 Nix 构建环境（非登录状态）下下载可能会遇到认证或网络握手问题：

* 
**建议**：如果构建时 VSCode 相关的 derivation 报错，请先在 `systemPackages` 中临时注释掉 `vscode` 。


* **解决**：待系统成功进入桌面环境并登录网络后，取消注释再次构建。

---

## 4. 执行系统构建

一切就绪后，在配置目录执行：

```bash
sudo nixos-rebuild switch --flake .#x12w-nix

```

## 变更记录

### 2026-12-08

- 恢复深色 Layan 桌面原先使用的 Breeze 窗框和 KWin 原生模糊。GTK 深色主题按 `Layan-Dark` 安装并选用。Ghostty 1.4.0 在 GTK 4.24 上将模糊半径从 5 调至 20，保留 Catppuccin Mocha、0.1 的背景不透明度和四叉树着色器。已在同一测试底图上与旧版比对。[Ghostty 1.4.0 的 GTK 变更](https://ghostty.org/docs/install/release-notes/1-4-0)
- Nixvim 的 `空格 w` 改为切换当前标签页右侧的彩色代码小地图。缩略图沿用 Catppuccin 语法配色，标出 Git 改动和诊断位置，点击可跳到对应代码。
- Nixvim 新增 Gitsigns 和 CodeDiff。普通模式下，`空格 gg` 打开当前仓库的 Lazygit，`空格 gd` 审阅差异，`空格 gf` 浏览当前文件历史。`[h` 和 `]h` 跳转改动块，`空格 gp` 预览，`空格 gs` 暂存当前块或选中行，`空格 gb` 查看当前行的提交。Lazygit 的作者配色已迁至新版配置字段。
- 修复 LSP 的 `gd` 和 `K`、文件树分屏和 `空格 w` 小地图。文件查询用 `空格 ff`，全文搜索用 `空格 fg`，在文件树定位当前文件用 `空格 fe`。格式化器由 Nixvim 安装，Git 提交说明可在独立标签页编辑，用 `:wq` 返回终端。

### 2026-12-07

- 安装镜像改用 nixpkgs 默认 LTS 内核。当前锁定版本为 Linux 6.18.63，可配合镜像内的 ZFS 2.4.4 使用。镜像关闭 ZFS 根池的强制导入。主机继续使用 CachyOS 7.3.5。
  实际生成的镜像为 17.44 GiB，在 QEMU 的 UEFI 和传统 BIOS 模式下均已启动到 KDE Plasma 桌面。xorriso 提示，部分老式 BIOS 可能无法通过 MBR 启动这么大的镜像。
- NVIDIA 615.78.08 的五个开放内核模块已通过 CachyOS 7.3.5 的编译验证，移除了 610 系列的编译参数补丁和重复的 Mesa 声明。[驱动变更记录](config/hardware/nvidia/README.md)
- 系统和 Home Manager 统一使用 nixpkgs 的 Ghostty 1.4.0。移除了旧版本固定和 systemd 服务覆盖，由 Plasma 的快捷键配置管理 `Ctrl+Alt+T`。
- KWin 通过系统提供的 Fcitx 5 桌面入口启动输入法，移除了失效的用户自启动项。下次应用配置时，Plasma 会清除旧的错误键名 `InputMethod[$e]`。同时移除了旧 GTK 备份删除脚本和已迁至 Fish 的空代理模块。
- Docker 恢复使用 nixpkgs 的默认构建，其 journald 库可以读取 Zstd 压缩日志。Coremail 沿用上游的 XWayland 设置，本地只指定系统 CA 证书路径。
- 移除了 `electron-40.10.5` 的安全例外。Zotero 10.0.9 仍依赖已停止安全维护的 Firefox ESR 140.17，配置只为该版本保留例外。
- 从 KDE 软件清单移除 Markdown 编辑器 Ghostwriter、代码可视化工具 CodeVis、计算器 Kalk 和共享目录管理器 Smb4K，同时移除 CodeVis 和 Smb4K 的本地打包定义及 Smb4K 的 D-Bus 注册。桌面计算器继续使用 KCalc。
