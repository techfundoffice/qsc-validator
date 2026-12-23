#!/usr/bin/env bash
set -euo pipefail
mkdir -p /data/gqrl /data/network

if [ ! -f /data/jwtsecret ]; then
  openssl rand -hex 32 | tr -d '\n' > /data/jwtsecret
  chmod 600 /data/jwtsecret
fi

if [ ! -d /data/gqrl/gqrl/chaindata ]; then
  echo "[qsc-gqrl] Initializing QSC Mainnet genesis (chain ID 7217)..."
  gqrl init --datadir /data/gqrl /network/genesis.json
fi

if [ -n "${EL_BOOTNODES:-}" ]; then
  mkdir -p /data/gqrl/gqrl
  printf '["%s"]\n' "$(echo "$EL_BOOTNODES" | sed 's/,/","/g')" > /data/gqrl/gqrl/static-nodes.json
fi

ARGS=(
  --datadir /data/gqrl
  --networkid 7217
  --syncmode full
  --http --http.addr 0.0.0.0 --http.port "${EL_HTTP_PORT:-17545}"
  --http.vhosts "*" --http.api net,qrl,web3
  --authrpc.addr 0.0.0.0 --authrpc.port "${EL_AUTH_PORT:-17551}"
  --authrpc.vhosts "*" --authrpc.jwtsecret /data/jwtsecret
  --port "${EL_P2P_PORT:-30717}" --discovery.port "${EL_P2P_PORT:-30717}"
  --nodiscover --maxpeers 50 --verbosity 3
)
[ -n "${PUBLIC_IP:-}" ] && ARGS+=(--nat "extip:${PUBLIC_IP}")
[ -n "${EL_BOOTNODES:-}" ] && ARGS+=(--bootnodes "${EL_BOOTNODES}")
[ -n "${EL_EXTRA:-}" ] && ARGS+=(${EL_EXTRA})


if [ -n "${EL_BOOTNODES:-}" ]; then
  (
    for i in $(seq 1 30); do [ -S /data/gqrl/gqrl.ipc ] && break; sleep 1; done
    for n in ${EL_BOOTNODES//,/ }; do
      gqrl attach --exec "admin.addPeer(\"$n\")" /data/gqrl/gqrl.ipc >/dev/null 2>&1 || true
    done
  ) &
fi

exec gqrl "${ARGS[@]}"
