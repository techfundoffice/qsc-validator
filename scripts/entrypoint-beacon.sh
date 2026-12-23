#!/usr/bin/env bash
set -euo pipefail
mkdir -p /data/beacon /data/network

if [ ! -f /data/network/genesis.ssz ]; then
  echo "[qsc-beacon] Decompressing QSC Mainnet genesis.ssz..."
  base64 -d /network/genesis.ssz.gz.b64 | gunzip > /data/network/genesis.ssz
fi

while [ ! -f /data/jwtsecret ]; do
  echo "[qsc-beacon] Waiting for /data/jwtsecret from gqrl..."
  sleep 1
done

ARGS=(
  --accept-terms-of-use=true
  --datadir=/data/beacon
  --execution-endpoint="http://${EL_AUTH_HOST:-gqrl}:${EL_AUTH_PORT:-17551}"
  --jwt-secret=/data/jwtsecret
  --chain-config-file=/network/config.yaml
  --genesis-state=/data/network/genesis.ssz
  --rpc-host=0.0.0.0 --rpc-port="${CL_RPC_PORT:-17000}"
  --grpc-gateway-host=0.0.0.0 --grpc-gateway-port="${CL_GATEWAY_PORT:-17500}"
  --p2p-tcp-port="${CL_P2P_TCP_PORT:-13717}"
  --p2p-udp-port="${CL_P2P_UDP_PORT:-12717}"
  --p2p-static-id
  --min-sync-peers=1
  --no-discovery
  --monitoring-port="${CL_MONITORING_PORT:-17080}"
  --verbosity=info
)
[ -n "${PUBLIC_IP:-}" ] && ARGS+=(--p2p-host-ip="${PUBLIC_IP}")
for p in ${CL_PEERS:-}; do
  ARGS+=(--peer="$p")
done
[ -n "${CL_EXTRA:-}" ] && ARGS+=(${CL_EXTRA})

exec beacon-chain "${ARGS[@]}"
