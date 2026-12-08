#!/bin/bash
set -euo pipefail
: "${COLIMA_CPU:=6}"
: "${COLIMA_MEMORY:=12}"
: "${COLIMA_DISK:=100}"

# Colima remembers these per profile, but only until the profile is recreated.
colima start --vm-type vz --mount-type virtiofs --network-preferred-route \
  --cpu "$COLIMA_CPU" --memory "$COLIMA_MEMORY" --disk "$COLIMA_DISK" || true
launchctl setenv DOCKER_HOST "unix://$HOME/.colima/default/docker.sock"
