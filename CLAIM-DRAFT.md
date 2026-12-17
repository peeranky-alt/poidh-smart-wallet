# poidh claim draft — bounty #1608 (DO NOT SUBMIT without Ade tap + wallet sign)
Title: poidh × Smart Wallet — EIP-7702-native frontend, zero intermediary
Image: screenshot.png
Description:
Live app: <DEPLOY_URL — pending Ade GitHub/Vercel login tap; interim preview https://muse.ai/files/1352866577918001/2585996038535266/p918botsk7pfv8n1hmwag4sm/index.html expires 2026-12-19>
GitHub (MIT): https://github.com/peeranky-alt/poidh-smart-wallet

Paste a poidh draft URL, connect an EIP-7702 smart account on Base, create/fund and settle the bounty directly. poidh v3 requires msg.sender == tx.origin, so contract wallets revert; a 7702 account keeps its address as both origin and sender while gaining smart powers — so no adapter contract, no ephemeral operator key, no custodian. Your smart account is the on-chain issuer, escrow funds in the transaction you sign, and on acceptClaim the winning claim NFT is transferred by unmodified poidh v3 straight into your smart wallet (app verifies ownerOf after settling).

Includes: draft loading from IPFS with edit fallback, on-chain account-type detection (0xef0100 delegation designator), solo/open creation, on-chain claim review + winner acceptance, NFT-delivery verification, OG card, and a Foundry proof suite (contract wallet reverts; full 7702 lifecycle with NFT landing in the smart account — 2/2 passing). Honest tradeoff documented: pure Safe/4337 wallets cannot issue directly under the tx.origin rule without a trusted intermediary, which this design refuses to reintroduce.
