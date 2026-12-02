# ImmortalWrt 25.12 多设备固件

[![Build Multi-Profile Immortalwrt 25.12](https://github.com/cakeuui0414/actions-immortalwrt-mt798x-6.6/actions/workflows/openwrt-builder.yml/badge.svg)](https://github.com/cakeuui0414/actions-immortalwrt-mt798x-6.6/actions/workflows/openwrt-builder.yml)
[![Release](https://img.shields.io/github/v/release/cakeuui0414/actions-immortalwrt-mt798x-6.6)](https://github.com/cakeuui0414/actions-immortalwrt-mt798x-6.6/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](./LICENSE)

基于 [chasey-dev/immortalwrt-mt798x-rebase](https://github.com/chasey-dev/immortalwrt-mt798x-rebase) 的 `25.12` 分支构建，面向 MT7981 / Filogic 平台，一次编译同时产出多台设备的可升级固件。

| 项目 | 值 |
| --- | --- |
| 系统基线 | ImmortalWrt 25.12 |
| 内核版本 | 6.12 |
| 目标平台 | `mediatek/filogic` |
| 架构 | `aarch64_cortex-a53` |
| 包管理器 | APK |
| 构建方式 | GitHub Actions（Multi-Profile） |
| 默认管理地址 | `10.0.0.1` |

## 目录

- [支持设备](#支持设备)
- [镜像文件说明](#镜像文件说明)
- [固件特性](#固件特性)
- [预装组件](#预装组件)
- [默认设置](#默认设置)
- [获取与刷机](#获取与刷机)
- [构建与更新机制](#构建与更新机制)
- [仓库文件说明](#仓库文件说明)
- [致谢与许可](#致谢与许可)

---

## 支持设备

当前配置启用 **3 款机型、6 个 profile**：

| 设备 | SoC | 内存 / 存储 | Profile | 输出镜像 | 说明 |
| --- | --- | --- | --- | --- | --- |
| **CMCC RAX3000M** | MT7981B | 512 MB RAM；128 MB SPI-NAND / 64 GB eMMC（算力版） | `cmcc_rax3000m` | `sysupgrade.itb` | 同一 profile 覆盖 NAND 与 eMMC 两种硬件；需匹配对应 U-Boot |
| **Cudy TR3000 v1** | MT7981BA | 512 MB DDR3；128 MB 或 256 MB SPI-NAND | `cudy_tr3000-v1` | `sysupgrade.bin` | 128 MB NAND 版本 |
| **Cudy TR3000 v1（256 MB）** | MT7981BA | 512 MB DDR3；256 MB SPI-NAND | `cudy_tr3000-256mb-v1` | `sysupgrade.bin` | 256 MB NAND 版本，与 128 MB 版本固件不通用 |
| **Cudy TR3000 v1（OpenWrt U-Boot）** | MT7981BA | 512 MB DDR3 | `cudy_tr3000-v1-ubootmod` | `sysupgrade.itb` | 适用于已刷 OpenWrt U-Boot 布局的设备 |
| **H3C Magic NX30 Pro（OpenWrt U-Boot）** | MT7981B | 256 MB RAM；128 MB SPI-NAND | `h3c_magic-nx30-pro` | `sysupgrade.itb` | 适用于已刷 OpenWrt U-Boot 布局的设备 |
| **H3C Magic NX30 Pro（MTK U-Boot）** | MT7981B | 256 MB RAM；128 MB SPI-NAND | `h3c_magic-nx30-pro-mtkuboot` | `factory.bin`、`sysupgrade.bin` | 适用于 MTK U-Boot 布局 |

> 设备硬件信息参考 OpenWrt TOH 与厂商资料。RAX3000M 普通版为 128 MB SPI-NAND，算力版为 64 GB eMMC；TR3000 有 128 MB / 256 MB 两种闪存版本，选购和刷机时务必区分。

---

## 镜像文件说明

Release 中的文件名格式大致为：

```text
<日期>-25.12-immortalwrt-mediatek-filogic-<profile>-sysupgrade.<ext>
```

例如：

```text
20261202-25.12-immortalwrt-mediatek-filogic-cudy_tr3000-256mb-v1-sysupgrade.bin
```

### 如何选择

| 文件后缀 / 名称 | 用途 |
| --- | --- |
| `sysupgrade.bin` | 从现有 OpenWrt / ImmortalWrt 系统升级，或匹配厂商/MTK U-Boot 布局时使用 |
| `sysupgrade.itb` | FIT 格式升级包，用于 OpenWrt U-Boot 布局 |
| `factory.bin` | 从原厂系统首次刷入时使用，仅 `h3c_magic-nx30-pro-mtkuboot` 产出 |

构建脚本会从 Release 中剔除 `preloader.bin`、`*-bl31-uboot.fip`、`*-gpt.bin`、`*-recovery.itb` 等引导文件。如需更换 U-Boot，请使用独立的刷机文件教程，不要只刷 `sysupgrade`。

> **重要**：同一型号的不同闪存容量、不同 U-Boot 布局之间通常不能直接互刷。刷错布局或容量可能导致无法启动。

---

## 固件特性

- **上游跟进**：基于 ImmortalWrt 25.12 / Linux 6.12，启用 MTK 闭源 WiFi 驱动与硬件加速。
- **多设备一次构建**：通过 `CONFIG_TARGET_MULTI_PROFILE=y` 同时生成 6 个 profile 的镜像。
- **APK 包管理**：25.12 默认使用 `apk`，预置 APK 软件源配置。
- **默认地址统一**：所有设备默认管理地址改为 `10.0.0.1`，避免与常见主路由网段冲突。
- **轻量可控**：插件清单由 `mtk_filogic.config` 明确控制，避免“全家桶”式预装。

---

## 预装组件

插件与组件以 `mtk_filogic.config` 为准，主要分为以下几类。

### 网络与加速

| 组件 | 说明 |
| --- | --- |
| `kmod-mt_wifi` | MediaTek 闭源无线驱动 |
| `kmod-mediatek_hnat` | MTK 硬件网络加速 / HNAT |
| `luci-app-turboacc-mtk` | MTK 加速配置界面 |
| `luci-app-eqos-mtk` | 基于 MTK 的 QoS |
| `luci-app-mwan3` | 多 WAN 策略路由 |
| `luci-app-nlbwmon` | 网络流量统计 |
| `dnsmasq-full` | DNS / DHCP 服务 |
| `firewall4` | nftables 防火墙 |

### 代理与远程访问

| 组件 | 说明 |
| --- | --- |
| `luci-app-clashoo` | Clash 类代理界面 |
| `luci-app-cloudflared` | Cloudflare Tunnel |
| `luci-app-ddns-go` | DDNS 动态域名 |
| `luci-app-tinyproxy` | HTTP 代理 |
| `luci-app-zerotier` | ZeroTier 虚拟组网 |

### 4G / 模组

| 组件 | 说明 |
| --- | --- |
| `luci-app-qmodem-next` | QModem 新版管理界面 |
| `luci-app-qmodem-ttlfw4` | QModem TTL / 防火墙配套 |
| `luci-app-3ginfo-lite` | 模组信息查看 |
| `luci-app-3cat` | 3G/4G 拨号管理 |

### 系统与界面

| 组件 | 说明 |
| --- | --- |
| `luci-theme-argon` | Argon 主题 |
| `luci-theme-glass` | Glass 主题 |
| `luci-app-argon-config` | Argon 主题设置 |
| `luci-app-package-manager` | APK 包管理界面 |
| `luci-app-store` | 应用商店 |
| `luci-app-quickstart` | 首次配置向导 |
| `luci-app-ramfree` | 内存释放 |
| `luci-app-ttyd` | Web 终端 |
| `luci-app-firewall` | 防火墙配置界面 |

> 当前配置中 `luci-app-passwall2`、`luci-app-ssr-plus`、`aria2`、`ksmbd`、`diskman`、`upnp`、`autoreboot` 为关闭状态；如需启用，请修改 `mtk_filogic.config` 后重新编译。

---

## 默认设置

| 项目 | 默认值 |
| --- | --- |
| 管理地址 | `10.0.0.1` |
| 主机名 | `ImmortalWrt` |
| 登录用户名 | `root` |
| 登录密码 | 空（首次登录后建议立即设置） |
| WiFi 名称 | 按 ImmortalWrt 默认规则生成 |
| WiFi 密码 | 空（不加密） |
| 包管理器 | `apk` |

---

## 获取与刷机

### 下载固件

- [Releases 页面](https://github.com/cakeuui0414/actions-immortalwrt-mt798x-6.6/releases)
- [Actions 构建记录](https://github.com/cakeuui0414/actions-immortalwrt-mt798x-6.6/actions/workflows/openwrt-builder.yml)

下载时请按上文的 profile 与镜像后缀选择，确认设备闪存容量和 U-Boot 布局一致。

### 刷机参考

| 设备 | 参考教程 |
| --- | --- |
| Cudy TR3000 v1 | [OpenWrt TOH: Cudy TR3000](https://openwrt.org/zh/toh/cudy/tr3000) / [中文三分区 DHCP U-Boot 教程](https://www.right.com.cn/forum/thread-8415351-1-1.html) |
| CMCC RAX3000M | [RAX3000M 刷机教程](https://www.cnblogs.com/mianfeijiaocheng/p/19412069) / [OpenWrt TOH: RAX3000M](https://openwrt.org/toh/hwdata/cmcc/cmcc%20rax3000m) |
| H3C NX30 Pro | [NX30 Pro 刷机教程](https://www.cnblogs.com/gloves7/p/18628961) / [OpenWrt TOH: NX30 Pro](https://openwrt.org/toh/h3c/magic_nx30_pro) |

> 刷机前请完整备份原厂固件和分区，尤其是 `factory` / `Factory` 分区。刷机有变砖风险，请确保了解救砖方式后再操作。

---

## 构建与更新机制

### 手动构建

在 Actions 页面手动运行 **Build Multi-Profile Immortalwrt 25.12** 即可立即编译。

### 自动检查

`update-checker.yml` 按 UTC 时间每月 `1、6、11、16、21、26、31` 日 `00:00`（北京时间 `08:00`）检查一次上游 `25.12` 分支 HEAD：

- 上游出现新 commit → 自动派发编译。
- defconfig 变化 → 创建 Issue 提醒，不直接触发编译。
- 同一 commit 已缓存 → 不重复编译；若编译失败需手动触发或等待上游新提交。

### 输出

- 编译成功后上传 Firmware Artifact。
- 同时创建 Release，包含固件文件和构建信息。
- 清理流程保留最近 2 次运行记录和最新 1 个 Release。

---

## 仓库文件说明

| 文件 | 用途 |
| --- | --- |
| `.github/workflows/openwrt-builder.yml` | 编译入口，指定源仓库、分支和配置文件 |
| `.github/workflows/image-builder.yml` | 实际构建流程，被 `openwrt-builder.yml` 复用 |
| `.github/workflows/update-checker.yml` | 定时检查上游更新并派发编译 |
| `.github/workflows/clean-up.yml` | 清理历史 Actions 与 Release |
| `mtk_filogic.config` | 设备 profile 与软件包配置 |
| `diy-part1.sh` | feeds 更新前的准备脚本（添加 kenzo / small / QModem feed） |
| `mtk_filogic.sh` | feeds 更新后的定制脚本（主题、代理、默认 IP、镜像标签等） |
| `files/etc/apk/repositories.d/customfeeds.list` | 预置 APK 软件源 |
| `release.md` | Release 正文模板 |

---

## 致谢与许可

- [chasey-dev/immortalwrt-mt798x-rebase](https://github.com/chasey-dev/immortalwrt-mt798x-rebase)
- [ImmortalWrt](https://github.com/immortalwrt/immortalwrt)
- [VIKINGYFY/OpenWRT-CI](https://github.com/VIKINGYFY/OpenWRT-CI)
- [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt)
- [softprops/action-gh-release](https://github.com/softprops/action-gh-release)
- [Microsoft Azure](https://azure.microsoft.com) / [GitHub Actions](https://github.com/features/actions)

本项目沿用 [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt) 的 [MIT License](https://github.com/P3TERX/Actions-OpenWrt/blob/main/LICENSE)。
