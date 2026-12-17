// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;
/// Minimal stand-in reproducing poidh v3's load-bearing rule:
/// create/accept require msg.sender == tx.origin (ContractsCannotCreateBounties).
contract MockClaimNFT {
    mapping(uint256 => address) public ownerOf;
    function mint(address to, uint256 id) external { ownerOf[id] = to; }
    function transfer(address to, uint256 id) external { require(ownerOf[id] == msg.sender, "not owner"); ownerOf[id] = to; }
}
contract MockPoidh {
    error ContractsCannotCreateBounties();
    MockClaimNFT public nft; uint256 public nextBounty = 1; uint256 public nextClaim = 1;
    struct Bounty { address issuer; uint256 amount; bool settled; }
    struct Claim { address issuer; uint256 bountyId; }
    mapping(uint256 => Bounty) public bounties; mapping(uint256 => Claim) public claims;
    mapping(address => uint256) public pendingWithdrawals;
    constructor(MockClaimNFT _nft) { nft = _nft; }
    modifier onlyOrigin() { if (msg.sender != tx.origin) revert ContractsCannotCreateBounties(); _; }
    function createSoloBounty(string calldata, string calldata) external payable onlyOrigin returns (uint256 id) {
        require(msg.value >= 0.001 ether, "min");
        id = nextBounty++; bounties[id] = Bounty(msg.sender, msg.value, false);
    }
    function createClaim(uint256 bountyId) external returns (uint256 id) {
        id = nextClaim++; claims[id] = Claim(msg.sender, bountyId); nft.mint(address(this), id);
    }
    function acceptClaim(uint256 bountyId, uint256 claimId) external onlyOrigin {
        Bounty storage b = bounties[bountyId]; Claim storage c = claims[claimId];
        require(b.issuer == msg.sender && c.bountyId == bountyId && !b.settled, "bad accept");
        b.settled = true;
        pendingWithdrawals[c.issuer] += b.amount * 975 / 1000; // 2.5% protocol fee, as poidh v3
        nft.transfer(b.issuer, claimId); // NFT to issuer = the smart account
    }
}
/// Trivial EIP-7702 delegation target: batch execute, owner = the account itself.
contract SmartAccount7702 {
    struct Call { address to; uint256 value; bytes data; }
    function execute(Call[] calldata calls) external payable {
        require(msg.sender == address(this), "only self");
        for (uint256 i; i < calls.length; i++) {
            (bool ok, bytes memory r) = calls[i].to.call{value: calls[i].value}(calls[i].data);
            if (!ok) assembly { revert(add(r, 32), mload(r)) }
        }
    }
    receive() external payable {}
}
/// Safe/4337-style contract wallet: calls originate from the contract, not tx.origin.
contract ContractWallet {
    function exec(address to, uint256 value, bytes calldata data) external returns (bytes memory) {
        (bool ok, bytes memory r) = to.call{value: value}(data);
        if (!ok) assembly { revert(add(r, 32), mload(r)) }
        return r;
    }
    receive() external payable {}
}
