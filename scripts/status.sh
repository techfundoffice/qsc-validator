#!/usr/bin/env bash
set -euo pipefail
EL_RPC="${EL_RPC:-http://127.0.0.1:17545}"
CL_API="${CL_API:-http://127.0.0.1:17500}"

echo "=== QSC Execution Client (gqrl) ==="
CHAIN_HEX=$(curl -s -X POST -H "Content-Type: application/json" -d '{"jsonrpc":"2.0","id":1,"method":"qrl_chainId","params":[]}' "$EL_RPC" | jq -r '.result // "unreachable"')
BLK_HEX=$(curl -s -X POST -H "Content-Type: application/json" -d '{"jsonrpc":"2.0","id":1,"method":"qrl_blockNumber","params":[]}' "$EL_RPC" | jq -r '.result // "0x0"')
PEERS_HEX=$(curl -s -X POST -H "Content-Type: application/json" -d '{"jsonrpc":"2.0","id":1,"method":"net_peerCount","params":[]}' "$EL_RPC" | jq -r '.result // "0x0"')
printf "chainId: %s  block: %d (%s)  peers: %d\n" "$CHAIN_HEX" "$((BLK_HEX))" "$BLK_HEX" "$((PEERS_HEX))"

echo ""
echo "=== QSC Consensus Client (beacon-chain) ==="
curl -s "$CL_API/qrl/v1/node/syncing" | jq '.data'
echo "Peers:"
curl -s "$CL_API/qrl/v1/node/peers" | jq '{connected: [.data[] | select(.state=="connected")] | length}'
echo "Finality:"
curl -s "$CL_API/qrl/v1/beacon/states/head/finality_checkpoints" | jq '.data | {finalized_epoch: .finalized.epoch, justified_epoch: .current_justified.epoch}'
