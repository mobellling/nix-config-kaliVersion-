# Coffee Roadtrip for Kali

这套 Kali Linux 桌面基于 [mimvoid 的 2024-11-27 Hyprland 配置](https://github.com/mimvoid/nix-config/tree/c2da7a16f00d740cb489da8c275e84747d62e085)。它使用原项目的 AGS 2 / Astal 三段顶栏、Catppuccin Macchiato、Kitty、fletchling 和 swww。内屏 `eDP-1` 默认缩放 160%，可在 [config/hyprland.conf](config/hyprland.conf) 调整。

## 安装

需要 Kali amd64、Nix、Hyprland 0.54、Kitty、eza、Fuzzel，以及 Bash、curl、tar 和 xz。启动器优先使用系统的命令，也会查找现有的 Nix 程序。Fcitx 5 拼音需要在 Kali 上先配置好。首次安装会从各自来源下载壁纸和 Hasklug Nerd Font 并验证 SHA-256。

```bash
git clone https://github.com/mobellling/nix-config-kaliVersion-.git
cd nix-config-kaliVersion-/coffee-roadtrip
./install.sh
```

`./install.sh` 将文件安装到 `~/.local/share/coffee-roadtrip`（或 `$XDG_DATA_HOME/coffee-roadtrip`），并在 `~/.local/bin` 创建启动入口。Nix 构建 AGS、fletchling 和 swww 等运行组件。已有安装的配置会继续使用原目录。基础快捷键可直接使用，剪贴板、截图、OCR 和录屏按需安装 `cliphist`、`wl-clipboard`、`grim`、`slurp`、`jq`、`tesseract`、`playerctl`、`hyprpicker` 和 `wf-recorder`。

## 启动与按键

按 **Ctrl+Alt+F4** 进入 tty4，用普通账户登录，运行 `~/.local/bin/coffee-roadtrip`。默认快捷键在 [config/keybinds.conf](config/keybinds.conf)。

| 快捷键 | 功能 |
| --- | --- |
| Win+Enter | Kitty 终端 |
| Win+空格 | 搜索应用。打开后按 Ctrl+空格切换 Fcitx 5 拼音 |
| Win+E | 文件管理器 |
| Win+1 到 Win+0 | 切换工作区 |
| Win+/ | 查看快捷键 |
| Win+Shift+Q | 会话菜单 |

## LightDM 开机进入和 tty1 的 Xfce

如果系统使用 LightDM 并已安装 Xfce，可以按当前账号启用以下配置。

```bash
sudo bash ./coffee-roadtrip-autologin.sh --enable-both
sudo bash ./coffee-roadtrip-autologin.sh --bind-tty4
```

重启后进入 tty4。按 **Ctrl+Alt+F1** 并登录后，tty1 启动原来的 Xfce。脚本支持 `--check`、`--check-tty4` 和 `--check-tty1`。关闭时依次使用 `--unbind-tty4`、`--disable-tty1`、`--disable`。

## 来源与许可

- 顶栏和样式来自 [mimvoid/nix-config 的历史提交](https://github.com/mimvoid/nix-config/tree/c2da7a16f00d740cb489da8c275e84747d62e085)，原项目许可为 [MIT](LICENSE-mimvoid)。
- [fletchling](https://github.com/mimvoid/fletchling/tree/66461a6f5c6ca86c4302b9095753454da359feb1) 源码和许可证位于 [vendor/fletchling](vendor/fletchling)。
- [Kali 打包的 Fuzzel 1.15 和 fcft 许可](libexec/fuzzel-ime) 随二进制保留。
- 壁纸是 [DANGERDROP 的 Coffee Roadtrip](https://github.com/mimvoid/wallpaper-stash/blob/main/wallpapers/dangerdrop_coffee-roadtrip.jpg)。字体来自 [Nerd Fonts 3.4.0](https://github.com/ryanoasis/nerd-fonts/releases/tag/v3.4.0)，许可在 [assets/fonts](assets/fonts)。
