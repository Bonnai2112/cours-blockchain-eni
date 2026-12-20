// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {MultiSigWallet} from "../contracts/multisig/MultiSigWallet.sol";

/// @notice Handler : seul point d'entrée du fuzzer. Il enchaîne des actions
///         « plausibles » (dépôt, soumission, confirmation, révocation, exécution)
///         et tient des variables fantômes (ghost) pour exprimer les invariants.
contract MultiSigHandler is Test {
    MultiSigWallet public immutable wallet;
    address[] internal owners;
    address public constant RECIPIENT = address(0xBEEF);

    uint256 public ghostDeposited; // somme des ETH déposés
    uint256 public ghostExecutedValue; // somme des `value` des transactions exécutées
    uint256 public ghostExecutedBelowThreshold; // exécutions observées sous le seuil (doit rester 0)
    uint256 public calls;

    constructor(MultiSigWallet wallet_, address[] memory owners_) {
        wallet = wallet_;
        owners = owners_;
    }

    function _owner(uint256 seed) internal view returns (address) {
        return owners[seed % owners.length];
    }

    function deposit(uint256 amount) external {
        amount = bound(amount, 0, 100 ether);
        vm.deal(address(this), amount);
        (bool ok, ) = address(wallet).call{value: amount}("");
        require(ok, "deposit failed");
        ghostDeposited += amount;
        calls++;
    }

    function submit(uint256 ownerSeed, uint256 value) external {
        value = bound(value, 0, 20 ether);
        vm.prank(_owner(ownerSeed));
        wallet.submitTransaction(RECIPIENT, value, "");
        calls++;
    }

    function confirm(uint256 ownerSeed, uint256 txSeed) external {
        uint256 count = wallet.getTransactionCount();
        if (count == 0) return;
        vm.prank(_owner(ownerSeed));
        try wallet.confirmTransaction(txSeed % count) {} catch {}
        calls++;
    }

    function revoke(uint256 ownerSeed, uint256 txSeed) external {
        uint256 count = wallet.getTransactionCount();
        if (count == 0) return;
        vm.prank(_owner(ownerSeed));
        try wallet.revokeConfirmation(txSeed % count) {} catch {}
        calls++;
    }

    function execute(uint256 ownerSeed, uint256 txSeed) external {
        uint256 count = wallet.getTransactionCount();
        if (count == 0) return;
        uint256 txId = txSeed % count;
        (, uint256 value, , , uint256 confirmations) = wallet.getTransaction(txId);
        vm.prank(_owner(ownerSeed));
        try wallet.executeTransaction(txId) {
            ghostExecutedValue += value;
            if (confirmations < wallet.threshold()) ghostExecutedBelowThreshold++;
        } catch {}
        calls++;
    }
}

/// @notice Invariants du MultiSigWallet (spécification du fil rouge).
/// hardhat-config: invariant.runs = 64
/// hardhat-config: invariant.depth = 64
contract MultiSigWalletInvariants is Test {
    MultiSigWallet internal wallet;
    MultiSigHandler internal handler;
    address[] internal owners;

    function setUp() public {
        owners.push(address(0xA11CE));
        owners.push(address(0xB0B));
        owners.push(address(0xC4A5));
        wallet = new MultiSigWallet(owners, 2);
        handler = new MultiSigHandler(wallet, owners);
        targetContract(address(handler)); // le fuzzer n'appelle QUE le handler
    }

    /// INV-1 : une transaction n'est jamais exécutée sans `threshold` confirmations.
    function invariant_neverExecutedWithoutThreshold() public view {
        assertEq(handler.ghostExecutedBelowThreshold(), 0);
        uint256 count = wallet.getTransactionCount();
        for (uint256 i = 0; i < count; i++) {
            (, , , bool executed, uint256 confirmations) = wallet.getTransaction(i);
            if (executed) assertGe(confirmations, wallet.threshold());
        }
    }

    /// INV-2 : solde du wallet = dépôts − valeurs exécutées.
    function invariant_balanceEqualsDepositsMinusExecuted() public view {
        assertEq(address(wallet).balance, handler.ghostDeposited() - handler.ghostExecutedValue());
        assertEq(handler.RECIPIENT().balance, handler.ghostExecutedValue());
    }

    /// INV-3 : numConfirmations == nombre de propriétaires ayant isConfirmed à true.
    function invariant_confirmationCountMatchesFlags() public view {
        uint256 count = wallet.getTransactionCount();
        for (uint256 i = 0; i < count; i++) {
            (, , , , uint256 confirmations) = wallet.getTransaction(i);
            uint256 flags;
            for (uint256 j = 0; j < owners.length; j++) {
                if (wallet.isConfirmed(i, owners[j])) flags++;
            }
            assertEq(confirmations, flags);
        }
    }

    /// INV-4 : propriétaires et seuil ne changent jamais (pas de fonction d'administration).
    function invariant_ownersAndThresholdAreStable() public view {
        assertEq(wallet.getOwners().length, 3);
        assertEq(wallet.threshold(), 2);
        assertLe(wallet.threshold(), wallet.getOwners().length);
    }
}
