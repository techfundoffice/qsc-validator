#!/usr/bin/env bash
set -euo pipefail
mkdir -p /data/validator

if [ -z "${FEE_RECIPIENT:-}" ]; then
  echo "[qsc-validator] ERROR: Set FEE_RECIPIENT=Q... in .env before starting validator." >&2
  exit 1
fi
if [ ! -d /validator-wallet/direct ]; then
  echo "[qsc-validator] ERROR: No validator wallet found in ./validator-wallet/direct." >&2
  echo "[qsc-validator] Run ./scripts/generate-keys.sh or import your keystore first." >&2
  exit 1
fi
if [ ! -f /validator-wallet/validator.pass ]; then
  echo "[qsc-validator] ERROR: Missing ./validator-wallet/validator.pass" >&2
  exit 1
fi

exec validator \
  --accept-terms-of-use=true \
  --datadir=/data/validator \
  --chain-config-file=/network/config.yaml \
  --beacon-rpc-provider="${BEACON_RPC_PROVIDER:-beacon:17000}" \
  --wallet-dir=/validator-wallet \
  --wallet-password-file=/validator-wallet/validator.pass \
  --suggested-fee-recipient="${FEE_RECIPIENT}" \
  --graffiti="${GRAFFITI:-QSC Community Validator}" \
  --monitoring-port="${VAL_MONITORING_PORT:-17081}"
