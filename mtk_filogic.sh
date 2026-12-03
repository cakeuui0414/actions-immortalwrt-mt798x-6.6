#!/bin/bash

# git clone -b 25.12 --single-branch --filter=blob:none https://github.com/chasey-dev/immortalwrt-mt798x-rebase immortalwrt-mt798x-rebase
# cd immortalwrt-mt798x-rebase

# git config --local https.proxy socks5://host.docker.internal:1080

# ./scripts/feeds update -a
# ./scripts/feeds install -a

# theme
rm -rf feeds/luci/themes/luci-theme-argon
git clone https://github.com/jerrykuku/luci-theme-argon.git package/luci-theme-argon
git clone https://github.com/jerrykuku/luci-app-argon-config.git package/luci-app-argon-config

# passwall
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 26.x feeds/packages/lang/golang

rm -rf feeds/packages/net/{xray-core,v2ray-geodata,sing-box,chinadns-ng,dns2socks,hysteria,ipt2socks,microsocks,naiveproxy,shadowsocks-libev,shadowsocks-rust,shadowsocksr-libev,simple-obfs,tcping,trojan-plus,tuic-client,v2ray-plugin,xray-plugin,geoview,shadow-tls}
git clone https://github.com/Openwrt-Passwall/openwrt-passwall-packages package/passwall-packages

rm -rf feeds/luci/applications/luci-app-passwall
# git clone https://github.com/Openwrt-Passwall/openwrt-passwall package/passwall-luci
git clone https://github.com/Openwrt-Passwall/openwrt-passwall2 package/passwall2-luci

# tailscale
# sed -i '/\/etc\/init\.d\/tailscale/d;/\/etc\/config\/tailscale/d;' feeds/packages/net/tailscale/Makefile
# git clone https://github.com/asvow/luci-app-tailscale package/luci-app-tailscale

# Modify default IP
# 24.10 默认 192.168.6.1；25.12 改回 192.168.1.1，两种都覆盖
sed -i -e 's/192\.168\.6\.1/10.0.0.1/g' -e 's/192\.168\.1\.1/10.0.0.1/g' package/base-files/files/bin/config_generate

# defconfig
# cp -f ../.config .config
# cp -f defconfig/mt7981-ax3000.config .config
sed -i 's|IMG_PREFIX:=|IMG_PREFIX:=$(shell TZ="Asia/Shanghai" date +"%Y%m%d")-25.12-|' include/image.mk
# make menuconfig

# Fix libxcrypt build error with musl fortify
# 25.12 已将 libxcrypt 移入 core: package/libs/xcrypt/libxcrypt，旧 feed 路径可能仍存在
for f in package/libs/xcrypt/libxcrypt/Makefile package/feeds/packages/libxcrypt/Makefile; do
  if [ -f "$f" ]; then
    sed -i '/^PKG_NAME:=libxcrypt/a PKG_FORTIFY_SOURCE:=0' "$f"
  fi
done

# 25.12 feed 的包（cloudflared/tailscale/adguardhome 等）依赖 golang1.27/host，
# 用 1.27 分支提供该依赖名，同时满足 cloudflared 2026.10.6 的 Go >= 1.27.3 要求
rm -rf feeds/packages/lang/golang
git clone https://github.com/kenzok8/golang -b 1.27 feeds/packages/lang/golang

# 25.12 feed 的 rust 1.96.0 预编译 LLVM CI 产物已被 Rust 上游清理（404），
# 升到 1.96.1（OpenWrt master 同版本），其预编译 LLVM 仍可下载，
# 保留 download-ci-llvm=true 直接走预编译包，避免源码编译 LLVM 耗时数小时。
RUST_MAKEFILE="feeds/packages/lang/rust/Makefile"
if [ -f "$RUST_MAKEFILE" ]; then
  sed -i \
    -e 's|^PKG_VERSION:=.*|PKG_VERSION:=1.96.1|' \
    -e 's|^PKG_HASH:=.*|PKG_HASH:=77a6ff3003a4ad0cb00697b043c879e3e1a15d945b1a1f63818903bfc3fa8b98|' \
    "$RUST_MAKEFILE"
fi

# ruby 3.4.13 的 configure 在 -Werror 下做链接测试，而 25.12 的 CONFIG_PKG_DT_RELR
# 会加 -zpack-relative-relocs，本机 bfd ld 不支持并输出告警，导致测试失败。
# 用 per-package 开关关闭 ruby 的 DT_RELR，不影响其它包。
RUBY_MAKEFILE="feeds/packages/lang/ruby/Makefile"
if [ -f "$RUBY_MAKEFILE" ]; then
  sed -i '/^PKG_NAME:=ruby/a PKG_DT_RELR:=0' "$RUBY_MAKEFILE"
fi

# 25.12 上游把 l1util 拆成独立包（l1parser 提供，且在 filogic DEFAULT_PACKAGES 中），
# 但 mtwifi-cfg 的 Makefile 仍自带旧的 l1util 安装行，两个包都提供
# sbin/l1util 与 sbin/l1dat，APK 镜像打包时报 "trying to overwrite ... owned by l1util"。
# 移除 mtwifi-cfg 中重复的两行，仅保留其独有的 l1dat_parser.lua。
MTWIFI_CFG_MAKEFILE="package/mtk/applications/mtwifi-cfg/Makefile"
if [ -f "$MTWIFI_CFG_MAKEFILE" ]; then
  sed -i \
    -e '/files\/l1util\/l1util/d' \
    -e '/l1util .*sbin\/l1dat/d' \
    "$MTWIFI_CFG_MAKEFILE"
fi

git clone https://github.com/rchen14b/luci-theme-glass.git package/luci-theme-glass

# QModem UI: 上游 overview.js / qmodem-next.css 自 2025-11 未变，继续整文件替换
cp "$GITHUB_WORKSPACE"/QModem/qmodem-next.css feeds/qmodem/luci/luci-app-qmodem-next/htdocs/luci-static/resources/qmodem/qmodem-next.css
cp "$GITHUB_WORKSPACE"/QModem/overview.js feeds/qmodem/luci/luci-app-qmodem-next/htdocs/luci-static/resources/view/qmodem/overview.js

# QModem vendor 脚本：基于上游当前版本打小补丁，保留新版 helper / 5G LAN 等改动
QMODEM_VENDOR="feeds/qmodem/application/qmodem/files/usr/share/qmodem/vendor/quectel.sh"
if [ -f "$QMODEM_VENDOR" ]; then
  patch -p1 -d feeds/qmodem --forward --batch --no-backup-if-mismatch \
    < "$GITHUB_WORKSPACE/QModem/quectel.sh.patch" \
    || echo "WARNING: QModem quectel.sh patch failed; upstream file kept"
else
  echo "WARNING: $QMODEM_VENDOR not found; skip QModem patch"
fi

# compile and build
# make download -j8
# make -j$(nproc)
