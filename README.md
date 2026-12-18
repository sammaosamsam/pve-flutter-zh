# VE 中文控制台 · Proxmox VE 官方 Flutter 客户端简体中文版

![图标](docs/icon.png)

Proxmox VE 官方手机客户端（Proxmox VE Companion，Flutter 编写）的**非官方简体中文本地化版本**。

> **本项目与 Proxmox Server Solutions GmbH 无隶属、赞助或背书关系**，不是官方产品。
> "Proxmox" 与 "Proxmox VE" 是其注册商标，应用内标识仅用于说明本客户端连接的软件产品。

## 为什么会有这个项目

官方安卓/iOS 客户端从 2020 年至今只有英文界面（官方论坛 2020 年回复称 i18n 在路线图上，至今未落地），
而 Web UI（浏览器访问 `https://IP:8006`）早就支持简体中文。手机浏览器打开的触摸版网页功能受限、
控制台体验差，所以直接把官方 Flutter 客户端做了中文化。

## 做了什么

- **界面汉化**：37 个 Dart 文件、491 条文案，覆盖登录、虚拟机/LXC 管理、电源操作、快照、
  备份、迁移、存储、网络、任务日志、设置等主要页面。只改显示层字符串，业务逻辑与 API 调用零改动。
- **修复上游登录缺陷（重要）**：官方版本的登录页会把用户名框里填的内容无条件拼上 `@域`。
  按照 Web UI 的习惯填 `root@pam` 时，实际发出的是 `root@pam@pam`；没选域时是 `root@null`，
  服务端一律返回 `401 authentication failure`——这是官方版本的真实缺陷，不是汉化引入的。
  本版本改为先按第一个 `@` 拆分，并兜底 `pam` 域，同时在输入框加了提示。
- **不改包名**：`com.proxmox.app.pve_flutter_frontend`，可与官方版共存安装、也可覆盖安装升级。
- **应用名与图标中性化**：叫「VE 中文控制台」，图标是自绘的「机架分层」标识——三条刀片服务器堆叠、最下层用橙色，表达虚拟化分层（`scripts/gen_icon.py` 生成），不使用上游商标图形。

## 下载与安装

到 [Releases](../../releases) 下载对应架构的 APK：

| 架构 | 适用设备 | 大小 |
| --- | --- | --- |
| `arm64-v8a` | 绝大多数近几年的安卓手机/平板（首选） | ≈22 MB |
| `armeabi-v7a` | 老机型（32 位 ARM） | ≈20 MB |
| `x86_64` | 安卓模拟器、Windows Subsystem for Android | ≈24 MB |

APK 为自签名（非官方证书），首次安装需允许"未知来源"，系统与官方版签名不同，
**不能直接覆盖官方版安装**，需要先卸载官方版（两者包名相同）。

安装后首次连接自签 HTTPS 的 PVE 会提示证书不受信任，按提示确认即可。

## 汉化范围与已知限制

- 已汉化：本地静态文案（按钮、标题、表单标签、提示语、错误模板）。
- 未汉化：**服务端返回的动态文本**——任务日志内容、API 错误原文、存储/节点/虚拟机名称，
  这些内容来自 PVE 服务端 API，客户端只负责原样显示。要彻底中文化需要在服务端侧解决。
- 少数极深层级页面（低频设置项、部分对话框的细节说明）仍是英文。
- iOS 版未提供：需要 Apple 开发者证书，且 AGPL-3.0 与 App Store 的分发条款存在冲突。

## 从源码构建

环境要求（实测通过的组合）：

| 组件 | 版本 |
| --- | --- |
| Flutter | 3.47.9（Dart 3.9） |
| JDK | 17（Temurin 17.0.21） |
| Android Gradle Plugin | 9.3.1 |
| Kotlin | 2.4.20 |
| Gradle | 9.5.0 |
| compileSdk / targetSdk | 36 |
| minSdk | 24 |

三个仓库必须并排放在同一目录，因为它们之间是相对路径依赖：

```
pve-hanhua/
├── pve_flutter_frontend/     # 本仓库（界面，含全部汉化改动）
├── proxmox_login_manager/    # 登录模块（需打入 patches/ 里的补丁）
└── proxmox_dart_api_client/  # API 客户端（无改动）
```

```bash
# 1. 取上游三个仓库（本仓库已是 frontend 的衍生版）
git clone https://git.proxmox.com/git/flutter/pve_flutter_frontend.git
git clone https://git.proxmox.com/git/flutter/proxmox_login_manager.git
git clone https://git.proxmox.com/git/flutter/proxmox_dart_api_client.git

# 2. 给 login_manager 打上登录修复 + 汉化补丁
cd proxmox_login_manager && git apply ../pve_flutter_frontend/patches/login-manager-zh.patch

# 3. 构建（脚本会自签一个本地密钥，密钥与口令不入库）
cd ../pve_flutter_frontend
./scripts/build.sh android-arm64     # 也可 android-arm / android-x64
./scripts/build-all-abi.sh           # 一次出三个架构
```

脚本会自动处理三个容易踩的坑：`*.g.dart` 代码生成文件不在上游仓库里（先跑 `build_runner`）、
上游 gitignore 掉了 `gradlew` 与 wrapper jar（从 Flutter SDK 模板补齐）、
release 构建强制要求签名材料（本地自签，`*.jks` / `key.properties` 已加入 `.gitignore`）。

## 目录说明

```
lib/         汉化后的界面代码（改动集中在文案）
patches/     依赖仓库的补丁（login_manager 的登录修复与汉化）
scripts/     一键构建脚本，支持按 ABI 出包
i18n/        翻译对照表（英文原文 → 中文译文）与术语规范
NOTICE       上游版权、修改说明与商标声明
LICENSE      AGPL-3.0
```

## 许可证

上游代码以 **GNU Affero General Public License v3.0 or later** 发布，本衍生版沿用同一许可证，见 [LICENSE](LICENSE)。

按 AGPL-3.0 第 5 条，本仓库明确标注了修改内容（见 [NOTICE](NOTICE)）。这意味着：

- 你可以自由使用、修改、再分发，包括商用；
- 但再分发（含通过网络提供服务）时必须提供完整对应源码，并保留原版权声明与许可声明；
- 不能把这个衍生版改成闭源发布，也不能以与本项目不同的条款再授权。

如果你把这个 App 放到应用商店，请自行确认商标与许可证合规性——本项目不提供任何担保。

## 致谢

- Proxmox Server Solutions GmbH 开源了这套 Flutter 客户端；
- PVE 社区的中文 Web UI 翻译为本项目的术语提供了参照。
