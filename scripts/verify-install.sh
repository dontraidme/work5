#!/usr/bin/env bash
set -euo pipefail

echo "deb [trusted=yes] http://${NEXUS_HOST}:8081/repository/syspulse/ ${APT_DIST} ${APT_COMPONENT}" > /etc/apt/sources.list.d/syspulse.list
apt-get update
apt-get install -y syspulse

dpkg -s syspulse | grep -E "^(Package|Version|Architecture)"
syspulse --version
syspulse
