// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {SafeBank} from "../contracts/fixed/SafeBank.sol";

/// @notice Exemple complet (modèle pour le TP10) : fuzz + invariant de solvabilité.
contract SafeBankHandler is Test {
    SafeBank public immutable bank;
    address[] public actors;
    mapping(address => uint256) public ghostBalance;
    uint256 public ghostTotal;

    constructor(SafeBank bank_) {
        bank = bank_;
        for (uint256 i = 1; i <= 5; i++) actors.push(address(uint160(0x1000 + i)));
    }

    function deposit(uint256 actorSeed, uint256 amount) external {
        address actor = actors[actorSeed % actors.length];
        amount = bound(amount, 1, 1_000 ether);
        vm.deal(actor, amount);
        vm.prank(actor);
        bank.deposit{value: amount}();
        ghostBalance[actor] += amount;
        ghostTotal += amount;
    }

    function withdraw(uint256 actorSeed) external {
        address actor = actors[actorSeed % actors.length];
        if (ghostBalance[actor] == 0) return;
        vm.prank(actor);
        bank.withdraw();
        ghostTotal -= ghostBalance[actor];
        ghostBalance[actor] = 0;
    }

    function actorCount() external view returns (uint256) {
        return actors.length;
    }
}

/// hardhat-config: invariant.runs = 64
/// hardhat-config: invariant.depth = 64
contract SafeBankInvariants is Test {
    SafeBank internal bank;
    SafeBankHandler internal handler;

    function setUp() public {
        bank = new SafeBank();
        handler = new SafeBankHandler(bank);
        targetContract(address(handler));
    }

    /// Solvabilité : l'ETH détenu couvre exactement la somme des soldes.
    function invariant_solvency() public view {
        assertEq(address(bank).balance, handler.ghostTotal());
        uint256 sum;
        for (uint256 i = 0; i < handler.actorCount(); i++) sum += bank.balances(handler.actors(i));
        assertEq(sum, address(bank).balance);
    }

    /// Fuzz : déposer puis retirer rend exactement la mise.
    function testFuzz_depositWithdrawRoundTrip(address user, uint96 amount) public {
        vm.assume(user.code.length == 0 && uint160(user) > 0x10000 && amount > 0);
        vm.deal(user, amount);
        vm.startPrank(user);
        bank.deposit{value: amount}();
        bank.withdraw();
        vm.stopPrank();
        assertEq(user.balance, amount);
        assertEq(bank.balances(user), 0);
    }
}
