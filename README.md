# poidh × Smart Wallet

Fund and manage [poidh](https://poidh.xyz) bounties directly from an **EIP-7702 smart account** on Base — no intermediary contract, no ephemeral operator key, no custodian. Built for [poidh bounty #1608](https://poidh.xyz/base/bounty/1608).

![screenshot](screenshot.png)

## Why EIP-7702 is the whole trick
poidh v3 enforces `msg.sender == tx.origin` on create/accept (`ContractsCannotCreateBounties`), so Safe / ERC-4337 contract wallets revert: their calls originate from the contract, not the transaction origin.
An EIP-7702 delegated account keeps its EOA address — `tx.origin == msg.sender == your smart account` — while gaining smart-account powers (batching, session keys, sponsorship, recovery, per your wallet). So the compatibility layer is **zero contracts**: the unmodified poidh v3 contract sees the smart account itself as issuer, escrow is funded in the same signed transaction, and on `acceptClaim` poidh transfers the winning claim NFT to the issuer — your smart wallet. Nothing ever sits in an operator wallet.

## What the app does
1. **Create & fund from a draft** — paste a `poidh.xyz/d/<cid>` draft URL (example pre-loaded), draft text loads from IPFS gateways with manual-edit fallback, set reward (≥0.001 ETH) and solo/open, sign once. The app detects your account type from on-chain bytecode: `0xef0100…` delegation designator = 7702 smart account ✅; plain EOA = works, enable Smart Account for smart powers; contract wallet = warned before you waste gas.
2. **Manage & confirm winner** — enter the poidh.xyz bounty ID, claims load directly from Base (`getClaimsByBountyId`), accept the winner from the same smart account (`acceptClaim`), then the app reads `ownerOf(claimId)` on the claim NFT contract and confirms delivery to your smart wallet.
Every write is simulated first; nothing is sent without your wallet confirmation.

## Supported wallets / honest tradeoffs
- **Supported:** EIP-7702 smart accounts on Base (e.g. MetaMask Smart Account and other 7702-capable wallets) via injected EIP-1193.
- **Not directly supported:** Safe / pure ERC-4337 contract wallets — poidh's `tx.origin` rule makes direct issuance impossible without an intermediary EOA, which reintroduces key-custody trust this design deliberately avoids. Safe users can use a 7702 account they control as issuer.
- **Trust assumptions:** your wallet's 7702 implementation (delegation target shown in-app before signing), Base RPC (`mainnet.base.org`, reads/simulations only), IPFS gateways for draft text (always review/edit before signing — the signed title/description are what count), viem via esm.sh CDN.
- **Security:** non-custodial; no keys handled by the app; no relayer; no adapter contract deployed; poidh v3 contracts unmodified:
  - Core (Base): `0x5555Fa783936C260f77385b4E153B9725feF1719`
  - Claim NFT (Base): `0x27e117cc9a8da363442e7bd0618939e3eeeacf6a`
  - 2.5% poidh protocol fee applies on accepted payouts, as usual.

## Run it
Static site, no build step: `python3 -m http.server 8000` then open `http://localhost:8000`, or deploy the folder to any static host (Vercel/Netlify/GitHub Pages). `og.png` is the Open Graph card.

## Proof / tests
`contracts/` contains a Foundry suite reproducing poidh v3's load-bearing rule against a minimal mock (same `tx.origin` check, escrow, 2.5% fee, NFT-to-issuer):
- `testContractWalletReverts` — Safe/4337-style contract wallet creation reverts `ContractsCannotCreateBounties`.
- `test7702LifecycleNftToSmartAccount` — a real EIP-7702 delegation (`vm.signAndAttachDelegation`, Prague) creates + funds a bounty, a claimant claims, the smart account accepts, payout = 97.5% credited, and `ownerOf(claimId) == smart account`, with the 23-byte delegation designator present.
Run: `cd contracts && forge test -vv` → **2 passed**.
End-to-end on Base mainnet follows the same calls the app simulates before signing; a live lifecycle needs the issuer's own funded smart account and signature, by design.

## License
MIT.
