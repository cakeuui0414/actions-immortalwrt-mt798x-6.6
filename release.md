![Badge]

# ImmortalWrt 25.12 多设备固件

基于 [chasey-dev/immortalwrt-mt798x-rebase](https://github.com/chasey-dev/immortalwrt-mt798x-rebase) 的 `25.12` 分支构建，Linux 6.12 内核，面向 MT7981 / Filogic 平台。一次编译同时产出多款设备的可升级固件。

## 构建信息

| 项目 | 值 |
| --- | --- |
| 系统基线 | ImmortalWrt 25.12 |
| 内核版本 | 6.12 |
| 目标平台 | `mediatek/filogic` |
| 架构 | `aarch64_cortex-a53` |
| 包管理器 | APK |
| 构建方式 | GitHub Actions · Multi-Profile |
| 默认管理地址 | `10.0.0.1` |

## 包含设备与镜像选择

| 设备 | Profile | 镜像文件 | 说明 |
| --- | --- | --- | --- |
| CMCC RAX3000M | `cmcc_rax3000m` | `sysupgrade.itb` | 覆盖 NAND / eMMC 两种硬件，需匹配对应 U-Boot |
| Cudy TR3000 v1 | `cudy_tr3000-v1` | `sysupgrade.bin` | 128 MB NAND 版本 |
| Cudy TR3000 v1（256 MB） | `cudy_tr3000-256mb-v1` | `sysupgrade.bin` | 256 MB NAND 版本 |
| Cudy TR3000 v1（OpenWrt U-Boot） | `cudy_tr3000-v1-ubootmod` | `sysupgrade.itb` | OpenWrt U-Boot 布局 |
| H3C Magic NX30 Pro（OpenWrt U-Boot） | `h3c_magic-nx30-pro` | `sysupgrade.itb` | OpenWrt U-Boot 布局 |
| H3C Magic NX30 Pro（MTK U-Boot） | `h3c_magic-nx30-pro-mtkuboot` | `factory.bin`、`sysupgrade.bin` | MTK U-Boot 布局 |

文件名格式：

```text
<日期>-25.12-immortalwrt-mediatek-filogic-<profile>-sysupgrade.<扩展名>
```

请按设备型号、闪存容量和 U-Boot 布局选择对应文件，不要混刷。

## 本次固件要点

- **上游跟进**：ImmortalWrt 25.12 / Linux 6.12，启用 MTK 闭源 WiFi 驱动与硬件加速。
- **APK 包管理**：25.12 默认使用 `apk`，已预置软件源配置。
- **统一默认地址**：所有设备默认改为 `10.0.0.1`。
- **QModem 定制**：
  - Miuix 风格概况页，支持自动 / 手动日夜间模式
  - 运营商中文识别，包含中国广电
  - 签约速率卡片（需模组支持 `AT+CGEQOSRDP`）
  - 基于上游当前版本打补丁，保留新版 helper、5G LAN 等特性
- **插件按需**：组件清单由 `mtk_filogic.config` 明确控制，未预装 Passwall2、SSR-Plus、Aria2、ksmbd、diskman、UPnP、autoreboot 等插件。

## 主要预装组件

- **网络与加速**：`kmod-mt_wifi`、`kmod-mediatek_hnat`、`luci-app-turboacc-mtk`、`luci-app-eqos-mtk`、`luci-app-mwan3`、`luci-app-nlbwmon`、`dnsmasq-full`、`firewall4`
- **代理与远程访问**：`luci-app-clashoo`、`luci-app-cloudflared`、`luci-app-ddns-go`、`luci-app-tinyproxy`、`luci-app-zerotier`
- **4G / 模组**：`luci-app-qmodem-next`、`luci-app-qmodem-ttlfw4`、`luci-app-3ginfo-lite`、`luci-app-3cat`
- **系统与界面**：`luci-theme-argon`、`luci-theme-glass`、`luci-app-argon-config`、`luci-app-package-manager`、`luci-app-store`、`luci-app-quickstart`、`luci-app-ramfree`、`luci-app-ttyd`、`luci-app-firewall`

完整清单以源码中的 `mtk_filogic.config` 为准。

## 默认设置

| 项目 | 默认值 |
| --- | --- |
| 管理地址 | `10.0.0.1` |
| 用户名 | `root` |
| 密码 | 空（首次登录后建议立即设置） |
| WiFi 名称 | 按 ImmortalWrt 默认规则生成 |
| WiFi 密码 | 空（不加密） |

## 刷机提醒

- 刷机前务必备份原厂固件和 `factory` / `Factory` 分区。
- 128 MB / 256 MB 闪存版本固件不通用；OpenWrt U-Boot 与 MTK U-Boot 布局也不通用。
- `factory.bin` 仅用于从原厂系统首次刷入，`sysupgrade.*` 用于已有 OpenWrt / ImmortalWrt 系统升级。
- 刷机有变砖风险，请确认设备硬件版本与救砖方式后再操作。

更多设备细节和刷机参考请查看仓库 [README](https://github.com/cakeuui0414/actions-immortalwrt-mt798x-6.6#readme)。

## 下载

- 本页 Assets 中为本次构建产出的固件。
- Actions Artifact 同时保留一份固件目录，入口见上方 Build Time 徽章。

## 致谢

感谢 [chasey-dev](https://github.com/chasey-dev/immortalwrt-mt798x-rebase)、[ImmortalWrt](https://github.com/immortalwrt/immortalwrt)、[VIKINGYFY/OpenWRT-CI](https://github.com/VIKINGYFY/OpenWRT-CI)、[P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt) 以及上游社区。
