# qsc-validator — Quantum Solution Coin (QSC) Mainnet Node & Validator Kit

One-command Docker Compose setup to run a **QSC Mainnet** full node (gqrl + beacon-chain) and optional **validator** (validator).
Built reproducibly from the public source at [techfundoffice/qsc-node](https://github.com/techfundoffice/qsc-node) and verified against network/BINARIES.sha256.

## Network Parameters (QSC Mainnet)

| Parameter | Value |
|---|---|
| Chain ID / Network ID | 7217 (0x1c31) |
| Consensus | Proof-of-Stake (QRL 2.0 / Project Zond fork, ML-DSA-87 post-quantum signatures) |
| Slot time / Epoch | 12 seconds / 128 slots (25.6 min per epoch) |
| Execution genesis hash | 0xe80f03c82f12b12bd97fb061b64cf63f5f95c545fda1f8692a33cab3220191fc |
| Beacon genesis fork version | 0x10000038 |
| Deposit contract | Q42424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242 |
| Full validator stake (MAX_EFFECTIVE_BALANCE) | **40,000 QSC** |
| Minimum single deposit (MIN_DEPOSIT_AMOUNT) | **2,000 QSC** |
| Ejection balance (EJECTION_BALANCE) | **20,000 QSC** |
| Public RPC | https://quantum-solution-coin-explorer.webmaster-bc8.workers.dev/rpc/mainnet |
| Live Staking & Validators | https://quantum-solution-coin-explorer.webmaster-bc8.workers.dev/stake |

## Hardware & Firewall Requirements

- **CPU:** 4+ vCPUs (x86_64)
- **RAM:** 8 GB minimum (16 GB recommended)
- **Disk:** 100 GB+ SSD/NVMe
- **OS:** Linux with Docker 24+ and Docker Compose v2
- **Open Ports (inbound & outbound):**
  - 30717/tcp and 30717/udp — Execution (gqrl) P2P
  - 13717/tcp and 12717/udp — Consensus (beacon-chain) P2P
  - Keep 17545 (EL HTTP RPC), 17551 (Engine API), 17000 (CL gRPC), and 17500 (CL REST API) bound to 127.0.0.1 only.

## 1. Quickstart: Run a Syncing Full Node

```bash
git clone https://github.com/techfundoffice/qsc-validator.git
cd qsc-validator
cp .env.example .env
# Optional but recommended: set PUBLIC_IP=<your-server-public-ip> in .env
docker compose up -d --build
```

Check sync progress (execution block, peer count, beacon head slot, finality):

```bash
./scripts/status.sh
```

View logs:

```bash
docker compose logs -f gqrl beacon
```

## 2. Public Mainnet Bootnodes

These are preconfigured in .env.example:

- **Execution (EL_BOOTNODES):**
  ```
  qnode://39d540d5f3e0a36d4cf45196f9b5300c283482477e3e9400cb8ac056c49daaf80701702f9538e7e17a1a5b1cc70e68123f8fa14565ccdefbd8f2e95fd599af23@5.9.123.251:30717?discport=0
  ```
- **Consensus (CL_PEERS):**
  ```
  /ip4/5.9.123.251/tcp/13717/p2p/16Uiu2HAmGYsL4qKgvSzAehKraYqNueqJrcmMrf4Lwkmf6xyoA9cZ
  ```

## 3. Becoming a Validator

> **WARNING — SLASHING RISK:** Never run the same validator key on two machines at the same time. Double-signing blocks or attestations causes immediate slashing and permanent loss of staked QSC. Before migrating a validator, stop the old instance, confirm zero validator processes remain, and transfer the slashing protection database.

1. **Wait for full sync:** Run ./scripts/status.sh and confirm is_syncing: false and sync_distance: "0".
2. **Generate ML-DSA-87 validator keys & deposit data:**
   Use the QRL/QSC staking deposit CLI targeting fork version 0x10000038, deposit amount 40000 QSC, and your ML-DSA-87 execution withdrawal address (Q...). Store your mnemonic offline.
3. **Import your validator keystore:**
   ```bash
   mkdir -p validator-wallet && chmod 700 validator-wallet
   # Put your wallet password in validator-wallet/validator.pass (chmod 600)
   ./scripts/generate-keys.sh /path/to/validator_keys
   ```
4. **Submit the 40,000 QSC deposit** to the mainnet deposit contract:
   - Contract: Q42424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242424242
   - Method: deposit(bytes pubkey, bytes withdrawal_credentials, bytes signature, bytes32 deposit_data_root) with value = 40000 QSC.
   - Because ML-DSA-87 validator pubkeys (2,592 bytes) and signatures (4,627 bytes) produce ~7.5 KB calldata, submit via CLI (gqrl / Go script) or see [the Stake QSC guide](https://quantum-solution-coin-explorer.webmaster-bc8.workers.dev/stake).
5. **Start the validator client:**
   Set FEE_RECIPIENT=Q... in .env, then run:
   ```bash
   docker compose --profile validator up -d
   docker compose logs -f validator
   ```

## 4. Monitoring

- Beacon Prometheus metrics: http://127.0.0.1:17080/metrics
- Validator Prometheus metrics: http://127.0.0.1:17081/metrics
- Live network validator dashboard: https://quantum-solution-coin-explorer.webmaster-bc8.workers.dev/stake

## Honest Caveats

- **Unaudited:** QSC mainnet has internal security reviews only and **no third-party audit**.
- **Risk of loss:** Staking involves real QSC. Bugs, downtime penalties, or slashing can permanently reduce your stake.
- **Decentralization in progress:** Check /stake for the live count of validators, independent operators, and the team's current share of stake.

## License

GPL-3.0 (matching [techfundoffice/qsc-node](https://github.com/techfundoffice/qsc-node) and upstream QRL).
