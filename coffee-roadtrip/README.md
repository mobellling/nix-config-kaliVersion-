# Coffee Roadtrip for Kali

按 **Win+空格** 打开应用搜索，再按 **Ctrl+空格** 切换 Fcitx 5 拼音。系统为 Kali amd64 时，搜索使用配置包里的 Fuzzel 1.15。

这套配置移植自 [mimvoid 在 2024 年 11 月 27 日发布的配置](https://github.com/mimvoid/nix-config/tree/c2da7a16f00d740cb489da8c275e84747d62e085)。桌面沿用 Hyprland、原版 AGS 2/Astal 状态栏、Catppuccin Macchiato 配色、Kitty、Hasklug Nerd Font、fletchling 和 swww。终端显示当前 Kali 会话的实际系统信息。

## 启动

按 **Ctrl+Alt+F4** 进入 Linux 的第 4 虚拟终端。用自己的 Kali 账户登录，再运行 `~/.local/bin/coffee-roadtrip`。会话启动后，可以继续用 Ctrl+Alt+F4 返回该桌面。在此设备上，**Ctrl+Alt+F7** 返回 Xfce。从此会话退出可按 **Super+Shift+Q**，再选择注销。

## 本机开机直接进入

在 Kali 的系统终端执行 `sudo bash ./coffee-roadtrip-autologin.sh --enable`。脚本为 `mobell` 配置 LightDM 自动登录，下次重启将尝试直接启动 Coffee Roadtrip。通过 LightDM 启动时，虚拟终端由 LightDM 分配。

启用自动登录后，可以再执行 `sudo bash ./coffee-roadtrip-autologin.sh --bind-tty4`，使 LightDM 从 tty4 分配首个显示，并在该配置启用时跳过 tty4 的文字登录服务。`--unbind-tty4` 会恢复原来的分配方式。

Xfce 仍可从登录界面的会话菜单选择。执行 `sudo bash ./coffee-roadtrip-autologin.sh --disable` 可关闭自动登录。启动日志保存在 `~/.local/state/coffee-roadtrip/session.log`。

## 把原来的 Xfce 放到 tty1

在已登录的 tty1 运行 `~/.local/bin/xfce-tty1`，即可在 `Ctrl+Alt+F1` 对应的虚拟终端启动原版 Xfce。此命令使用当前用户原来的 Xfce 配置。

执行 `sudo bash ./coffee-roadtrip-autologin.sh --enable-both` 后，下次开机会进入 Coffee Roadtrip。在 tty1 登录 `mobell` 时，Xfce 会自动启动。使用 `--disable-tty1` 可以取消 tty1 登录后的自动启动。

## 安装到另一台 Kali 机器

在配置目录运行 `./install.sh`。运行环境由 Nix 构建。原生会话使用 Hyprland 0.54，需有可用的 Wayland 图形驱动，以及 Kitty、eza 和 Fuzzel。这些程序也可以来自当前用户的 Nix 安装。`~/.local/bin/coffee-roadtrip --check` 检查 Hyprland 配置。

## 来源

- AGS / Astal 使用原项目锁定的提交，状态栏和 SCSS 来自原项目。网络和亮度组件已适配 Kali。`home-manager` 中的 NixOS 文件供查阅，启动器直接加载 `config/hyprland.conf`。
- [fletchling](https://github.com/mimvoid/fletchling/tree/66461a6f5c6ca86c4302b9095753454da359feb1) 的源码和许可位于 `vendor/fletchling`。
- 壁纸是 [DANGERDROP 的 Coffee Roadtrip](https://github.com/mimvoid/wallpaper-stash/blob/main/wallpapers/dangerdrop_coffee-roadtrip.jpg)。Hasklug 的许可位于 `assets/fonts`。
