#!/bin/sh
# Builds fedorizedubuntu_<version>_all.deb from pkg/. Usage: sh build.sh
set -e
cd "$(dirname "$0")"
v=$(sed -n 's/^Version: //p' pkg/DEBIAN/control)
out="fedorizedubuntu_${v}_all.deb"
chmod 755 pkg/DEBIAN/postinst pkg/DEBIAN/prerm pkg/DEBIAN/postrm pkg/usr/bin/fedorize pkg/usr/lib/fedorizedubuntu/*
chmod 644 pkg/usr/lib/fedorizedubuntu/common
# dpkg-deb may be switched off by FedorizedUbuntu itself: fall back to its parked copy.
D=$(command -v dpkg-deb || ls /var/lib/fedorizedubuntu/parked/usr/bin/dpkg-deb /opt/deb-hidden/dpkg-deb 2>/dev/null | head -1)
"$D" --root-owner-group --build pkg "$out"
ls -la "$out"
