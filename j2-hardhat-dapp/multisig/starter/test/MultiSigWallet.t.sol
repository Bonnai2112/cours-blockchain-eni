// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {MultiSigWallet} from "../contracts/MultiSigWallet.sol";

/// Tests unitaires Solidity (exécutés directement dans l'EVM par Hardhat 3).
contract MultiSigWalletTest is Test {
    MultiSigWallet wallet;

    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    address carol = makeAddr("carol");
    address mallory = makeAddr("mallory");

    function setUp() public {
        address[] memory owners = new address[](3);
        owners[0] = alice;
        owners[1] = bob;
        owners[2] = carol;
        wallet = new MultiSigWallet(owners, 2);
        vm.deal(address(wallet), 10 ether);
    }

    function test_InitialState() public view {
        assertEq(wallet.threshold(), 2);
        assertEq(wallet.getOwners().length, 3);
        assertTrue(wallet.isOwner(bob));
        assertFalse(wallet.isOwner(mallory));
    }

    // TODO A : test_SubmitConfirmExecute (vm.prank pour changer d'expéditeur)
    // TODO B : test_RevertWhen_NotOwner (vm.expectRevert(MultiSigWallet.NotOwner.selector))
    // TODO C : test_RevertWhen_NotEnoughConfirmations
    //          (vm.expectRevert(abi.encodeWithSelector(..., 1, 2)))
    // TODO D : testFuzz_ExecuteTransfersExactAmount(address to, uint256 amount)
    //          - amount = bound(amount, 0, address(wallet).balance);
    //          - vm.assume(...) pour écarter les adresses spéciales
    //          - vérifier les soldes avant / après
}
