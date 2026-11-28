# Google Emoji for Android

Systemlessly replaces Samsung One UI 5+ (and Android 13+/OEM) Emoji with Google Noto Color Emoji.

支持 **Magisk / KernelSU / APatch** 的系统无感 Emoji 替换模块，将三星 One UI 及主流 Android OEM 设备的系统 Emoji 替换为 Google 原生 **Noto Color Emoji**（COLRv1）。

<p align="center">
  <img src="assets/pig-descends.jpg" alt="猪降临..." width="280" />
  <br />
  <strong>把你的三星猪、OPPO 猪、vivo 猪、小米猪全部替换为安卓猪！</strong>
</p>

## 功能特性

- **系统版本校验**：安装前自动检查 Android API 级别，要求 **Android 13 (API 33)** 及以上版本（内置字体为 COLRv1 格式，Android 12 及以下无法渲染）。
- **智能匹配替换**：自动扫描 `/system/fonts` 与 `/product/fonts` 中常见的系统 Emoji 字体文件（如 `SamsungColorEmoji.ttf`、`NotoColorEmoji.ttf`、`NotoColorEmojiLegacy.ttf`、`NotoColorEmojiFlags.ttf`、`HwColorEmoji.ttf`、`LGColorEmoji.ttf`、`AndroidEmoji-htc.ttf`、`ColorUniEmoji.ttf`、`DcmColorEmoji.ttf`、`CombinedColorEmoji.ttf`），按设备实际存在的文件名按需替换，避免冗余文件。
- **动态生效状态检测**：
  - 安装完成后模块简介先显示待重启 / 未生效状态提示。
  - 开机后由 `service.sh` 对比系统生效字体与安装记录（`state.conf` 中的 SHA-256 / MD5 / 文件大小），确认挂载成功后更新模块简介为已加载状态；未生效时提示检查元模块或重启状态。
  - 停用模块后，由安装时写入 `/data/adb/service.d/oneui_google_emoji.sh` 的恢复脚本在下次开机时将简介还原为原始静态说明。
- **完整卸载清理**：通过 `uninstall.sh` 清理模块目录字体副本、暂存更新目录以及 `/data/adb/service.d/oneui_google_emoji.sh`。

## 环境要求

- **系统版本**：Android 13 (API 33) 及以上
- **Root 管理器**：
  - **Magisk** v20.4+
  - **KernelSU / APatch**：需配合支持挂载的元模块（如 `meta-overlayfs`、`magic_mount` 等）使用

## 内置字体信息

- **字体**：Noto Color Emoji（COLRv1）
- **版本**：`Version 2.055;GOOG;noto-emoji:20260909:d95d1b76f2c62771c34acbbcd7269145e8398e10`
- **上游项目**：[googlefonts/noto-emoji](https://github.com/googlefonts/noto-emoji)

## 目录结构

```text
.
├── META-INF/
│   └── com/
│       └── google/
│           └── android/
│               ├── update-binary    # 模块安装引导脚本
│               └── updater-script   # 刷机包占位脚本
├── assets/
│   └── pig-descends.jpg             # README 配图
├── system/
│   └── fonts/
│       └── NotoColorEmoji.ttf       # 内置 Google Noto Color Emoji（COLRv1）
├── customize.sh                     # 安装逻辑：系统版本校验、字体扫描替换、指纹记录与状态初始化
├── module.prop                      # 模块元数据（名称、版本、静态简介等）
├── restore-desc.sh                  # 模块停用后于 service.d 执行的简介恢复脚本
├── service.sh                       # 开机校验字体指纹并更新模块动态简介
├── uninstall.sh                     # 卸载清理脚本（字体副本、残留目录与 service.d 脚本）
├── LICENSE                          # 模块脚本开源许可（MIT）
├── NOTICE                           # 内置字体版权与 SIL OFL-1.1 声明
└── README.md
```

## 打包与安装

1. 从 [Releases](../../releases) 下载模块压缩包（或在仓库根目录排除 `.git`、`assets/`、文档与许可文件后打包为 `.zip`）。
2. 在 Magisk / KernelSU / APatch 管理器中选择「从本地安装」刷入模块。
3. 重启设备后，可在管理器模块卡片简介查看是否成功加载。

## 开源许可

- 本模块脚本及配置文件（`customize.sh`、`service.sh`、`restore-desc.sh`、`uninstall.sh`、`META-INF/` 等）基于 [MIT License](LICENSE) 开源。
- 内置字体文件 `system/fonts/NotoColorEmoji.ttf` 版权归 Google Inc. 所有，遵循 [SIL Open Font License 1.1](http://scripts.sil.org/OFL)（详见 [NOTICE](NOTICE)）。
