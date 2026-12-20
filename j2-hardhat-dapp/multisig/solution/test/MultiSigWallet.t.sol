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

    function test_SubmitConfirmExecute() public {
        vm.prank(alice);
        uint256 txId = wallet.submitTransaction(mallory, 1 ether, "");

        vm.prank(alice);
        wallet.confirmTransaction(txId);
        vm.prank(bob);
        wallet.confirmTransaction(txId);

        vm.prank(carol);
        wallet.executeTransaction(txId);

        assertEq(mallory.balance, 1 ether);
        (, , , bool executed, uint256 n) = wallet.getTransaction(txId);
        assertTrue(executed);
        assertEq(n, 2);
    }

    function test_RevertWhen_NotOwner() public {
        vm.prank(mallory);
        vm.expectRevert(MultiSigWallet.NotOwner.selector);
        wallet.submitTransaction(mallory, 1 ether, "");
    }

    function test_RevertWhen_NotEnoughConfirmations() public {
        vm.startPrank(alice);
        uint256 txId = wallet.submitTransaction(mallory, 1 ether, "");
        wallet.confirmTransaction(txId);
        vm.expectRevert(abi.encodeWithSelector(MultiSigWallet.NotEnoughConfirmations.selector, 1, 2));
        wallet.executeTransaction(txId);
        vm.stopPrank();
    }

    function test_ExpectEmit_Deposit() public {
        vm.deal(mallory, 1 ether);
        vm.expectEmit(true, false, false, true, address(wallet));
        emit MultiSigWallet.Deposit(mallory, 1 ether, 11 ether);
        vm.prank(mallory);
        (bool ok, ) = address(wallet).call{value: 1 ether}("");
        assertTrue(ok);
    }

    /// Test fuzz : Hardhat génère de nombreuses valeurs de `amount` et `to`.
    /// Propriété : après exécution, le solde du portefeuille diminue exactement
    /// de `amount` et le destinataire reçoit exactement `amount`.
    function testFuzz_ExecuteTransfersExactAmount(address to, uint256 amount) public {
        amount = bound(amount, 0, address(wallet).balance);
        // On écarte les adresses « spéciales » (précompilés, le wallet, le cheatcode vm…)
        vm.assume(to.code.length == 0 && uint160(to) > 0x1000 && to != address(wallet));
        assumeNotForgeAddress(to);

        uint256 walletBefore = address(wallet).balance;
        uint256 toBefore = to.balance;

        vm.prank(alice);
        uint256 txId = wallet.submitTransaction(to, amount, "");
        vm.prank(alice);
        wallet.confirmTransaction(txId);
        vm.prank(bob);
        wallet.confirmTransaction(txId);
        vm.prank(alice);
        wallet.executeTransaction(txId);

        assertEq(address(wallet).balance, walletBefore - amount);
        assertEq(to.balance, toBefore + amount);
    }

    /// Fuzz : n'importe quelle adresse non propriétaire est rejetée.
    function testFuzz_RevertWhen_CallerIsNotOwner(address caller) public {
        vm.assume(!wallet.isOwner(caller));
        vm.prank(caller);
        vm.expectRevert(MultiSigWallet.NotOwner.selector);
        wallet.submitTransaction(caller, 0, "");
    }
}
