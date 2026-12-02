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

rm -rf feeds/packages/lang/golang
git clone https://github.com/kenzok8/golang -b 1.26 feeds/packages/lang/golang

# cloudflared 2026.10.6 要求 Go >= 1.27.3，但当前 toolchain 是 1.26.x；
# 固定到最后一个支持 Go 1.26 的版本，避免 golang1.27/host 依赖不存在导致编译失败
CLOUDFLARED_MAKEFILE="feeds/packages/net/cloudflared/Makefile"
if [ -f "$CLOUDFLARED_MAKEFILE" ]; then
  sed -i \
    -e 's|^PKG_VERSION:=.*|PKG_VERSION:=2026.10.0|' \
    -e 's|^PKG_HASH:=.*|PKG_HASH:=60203c146da07015fda8b1c583939828913f1310d63716666124a89c0f86bd8c|' \
    -e 's|^PKG_BUILD_DEPENDS:=golang1.27/host|PKG_BUILD_DEPENDS:=golang/host|' \
    "$CLOUDFLARED_MAKEFILE"
fi

# 25.12 feed 的 rust 1.96.0 默认下载预编译 LLVM（download-ci-llvm=true），
# 但 Rust 上游已清理该版本的 CI 产物，下载 404 导致 rust/host 编译失败。
# 与 OpenWrt master 保持一致，改为从源码构建 LLVM。
RUST_MAKEFILE="feeds/packages/lang/rust/Makefile"
if [ -f "$RUST_MAKEFILE" ]; then
  sed -i 's|--set=llvm.download-ci-llvm=true|--set=llvm.download-ci-llvm=false|' "$RUST_MAKEFILE"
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
