// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;
import "../src/Mocks.sol";
interface Vm {
    function deal(address, uint256) external;
    function startPrank(address, address) external;
    function stopPrank() external;
    function signAndAttachDelegation(address, uint256) external;
    function expectRevert(bytes4) external;
    function addr(uint256) external returns (address);
}
contract Poidh7702Test {
    Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);
    uint256 constant ISSUER_KEY = 0xA11CE;
    address issuer; address claimant = address(0xC1A1);
    MockPoidh poidh; MockClaimNFT nft; SmartAccount7702 impl;
    function setUp() public {
        issuer = vm.addr(ISSUER_KEY);
        nft = new MockClaimNFT(); poidh = new MockPoidh(nft); impl = new SmartAccount7702();
        vm.deal(issuer, 1 ether); vm.deal(claimant, 1 ether);
    }
    function testContractWalletReverts() public {
        ContractWallet safe = new ContractWallet(); vm.deal(address(safe), 1 ether);
        bytes memory data = abi.encodeCall(MockPoidh.createSoloBounty, ("t", "d"));
        vm.startPrank(address(0xBEEF), address(0xBEEF));
        vm.expectRevert(MockPoidh.ContractsCannotCreateBounties.selector);
        safe.exec(address(poidh), 0.01 ether, data);
        vm.stopPrank();
    }
    function test7702LifecycleNftToSmartAccount() public {
        vm.signAndAttachDelegation(address(impl), ISSUER_KEY);
        // issuer is now a smart account; tx.origin == msg.sender == issuer
        vm.startPrank(issuer, issuer);
        uint256 bountyId = poidh.createSoloBounty{value: 0.01 ether}("t", "d");
        vm.stopPrank();
        vm.startPrank(claimant, claimant);
        uint256 claimId = poidh.createClaim(bountyId);
        vm.stopPrank();
        vm.startPrank(issuer, issuer);
        poidh.acceptClaim(bountyId, claimId);
        vm.stopPrank();
        require(nft.ownerOf(claimId) == issuer, "NFT must land in smart account");
        require(poidh.pendingWithdrawals(claimant) == 0.01 ether * 975 / 1000, "payout minus 2.5% fee");
        require(issuer.code.length == 23, "7702 delegation designator present");
    }
}
