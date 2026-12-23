#!/usr/bin/env bash
# Import ML-DSA-87 validator keystores into ./validator-wallet for Docker Compose.
# NEVER run the same validator key on two machines at the same time (slashing risk!).
set -euo pipefail
KEYS_DIR="${1:-}"
if [ -z "$KEYS_DIR" ] || [ ! -d "$KEYS_DIR" ]; then
  echo "Usage: $0 <path-to-validator-keys-dir>"
  echo "Generate ML-DSA-87 deposit keystores first with the QRL/QSC staking-deposit-cli (chain ID 7217, fork version 0x10000038),"
  echo "then run this script to import them into ./validator-wallet."
  exit 1
fi
mkdir -p ./validator-wallet
chmod 700 ./validator-wallet
if [ ! -f ./validator-wallet/validator.pass ]; then
  echo "Create ./validator-wallet/validator.pass with your wallet password (chmod 600) first."
  exit 1
fi
docker run --rm -it \
  -v "$(pwd)/validator-wallet:/validator-wallet" \
  -v "$(cd "$KEYS_DIR" && pwd):/import-keys:ro" \
  --entrypoint validator \
  qsc-node:mainnet \
  accounts import \
  --accept-terms-of-use=true \
  --keys-dir=/import-keys \
  --wallet-dir=/validator-wallet \
  --wallet-password-file=/validator-wallet/validator.pass
echo "Done. Verify imported accounts with: validator accounts list --wallet-dir=./validator-wallet"
