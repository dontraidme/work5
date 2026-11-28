#!/usr/bin/env bash
set -euo pipefail

apt-get update -qq && apt-get install -y -qq curl dpkg-dev >/dev/null

PKG=syspulse
VER=$(grep -oP 'const Version = "\K[0-9.]+' main.go)
ROOT=build/${PKG}_${VER}

mkdir -p "${ROOT}/DEBIAN" "${ROOT}/usr/bin"
cp dist/syspulse "${ROOT}/usr/bin/${PKG}"
chmod 755 "${ROOT}/usr/bin/${PKG}"

cat > "${ROOT}/DEBIAN/control" <<EOC
Package: ${PKG}
Version: ${VER}
Section: utils
Priority: optional
Architecture: amd64
Maintainer: DevOps Team <devops@example.com>
Description: Lightweight CLI tool for a system health snapshot
 Reads /proc and reports uptime, load average and memory info.
Depends: libc6 (>= 2.17)
EOC

DEB_NAME="${PKG}_${VER}_amd64.deb"
dpkg-deb --build --root-owner-group "${ROOT}" "dist/${DEB_NAME}"

curl --fail --silent --show-error \
  -X POST \
  --user "${NEXUS_USER}:${NEXUS_PASSWORD}" \
  -H "Content-Type: multipart/form-data" \
  --data-binary "@dist/${DEB_NAME}" \
  "http://${NEXUS_HOST}:8081/repository/syspulse/"

echo "Published ${DEB_NAME} to Nexus"
sleep 3
