// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {MockERC20} from "../contracts/mocks/MockERC20.sol";
import {SafeShareVault} from "../contracts/fixed/SafeShareVault.sol";
import {VulnerableShareVault} from "../contracts/vulnerable/VulnerableShareVault.sol";

interface IShareVault {
    function deposit(uint256 assets) external returns (uint256);
    function withdraw(uint256 assets) external returns (uint256);
    function convertToAssets(uint256 shares) external view returns (uint256);
    function sharesOf(address user) external view returns (uint256);
    function totalShares() external view returns (uint256);
    function totalAssets() external view returns (uint256);
}

/// @notice Propriétés d'arrondi d'un coffre à parts (SC07:2026).
/// TP10 : remplacer `new SafeShareVault` par `new VulnerableShareVault` dans setUp()
///        et observer le contre-exemple trouvé par le fuzzer.
contract ShareVaultFuzzTest is Test {
    MockERC20 internal asset;
    IShareVault internal vault;
    address internal constant ALICE = address(0xA11CE);
    address internal constant USER = address(0x05E5);

    function setUp() public {
        asset = new MockERC20("Vault Asset", "VA");
        vault = IShareVault(address(new SafeShareVault(asset)));
        vm.prank(ALICE);
        asset.approve(address(vault), type(uint256).max);
        vm.prank(USER);
        asset.approve(address(vault), type(uint256).max);
    }

    function _prepare(uint256 seed, uint256 yield_, uint256 userDeposit) internal returns (bool) {
        seed = bound(seed, 1, 1e24);
        yield_ = bound(yield_, 0, 1e24);
        userDeposit = bound(userDeposit, 1, 1e24);
        asset.mint(ALICE, seed);
        vm.prank(ALICE);
        vault.deposit(seed);
        asset.mint(address(vault), yield_); // rendement : le prix d'une part augmente
        if ((userDeposit * vault.totalShares()) / vault.totalAssets() == 0) return false; // dépôt trop petit
        asset.mint(USER, userDeposit);
        vm.prank(USER);
        vault.deposit(userDeposit);
        return true;
    }

    /// P1 : la valeur des parts brûlées couvre TOUJOURS les actifs retirés.
    function testFuzz_withdrawBurnsEnoughShares(uint256 seed, uint256 yield_, uint256 userDeposit, uint256 amount)
        public
    {
        if (!_prepare(seed, yield_, userDeposit)) return;
        uint256 maxOut = vault.convertToAssets(vault.sharesOf(USER));
        if (maxOut == 0) return;
        amount = bound(amount, 1, maxOut);
        uint256 totalSharesBefore = vault.totalShares();
        uint256 totalAssetsBefore = vault.totalAssets();

        vm.prank(USER);
        uint256 burned = vault.withdraw(amount);

        // TODO : exprimer « burned × totalAssets ≥ amount × totalShares » (valeurs AVANT le retrait)
        burned; totalSharesBefore; totalAssetsBefore; // à utiliser dans l'assertion
    }

    /// P2 : déposer puis tout retirer ne rapporte jamais plus que la mise.
    function testFuzz_noFreeMoney(uint256 seed, uint256 yield_, uint256 userDeposit) public {
        if (!_prepare(seed, yield_, userDeposit)) return;
        uint256 out = vault.convertToAssets(vault.sharesOf(USER));
        if (out > 0) {
            vm.prank(USER);
            vault.withdraw(out);
        }
        // TODO : le solde final de USER ne dépasse pas userDeposit (borné comme dans _prepare)
    }

    /// Démonstration concrète du bug (toujours vraie) : sur la version vulnérable,
    /// un retrait d'une valeur < 1 part ne brûle aucune part.
    function test_vulnerableVaultBurnsZeroShares() public {
        VulnerableShareVault bad = new VulnerableShareVault(asset);
        asset.mint(ALICE, 1_000);
        vm.startPrank(ALICE);
        asset.approve(address(bad), type(uint256).max);
        bad.deposit(1_000);
        vm.stopPrank();
        asset.mint(address(bad), 999_000); // 1 part = 1 000 unités
        vm.prank(ALICE);
        uint256 burned = bad.withdraw(999);
        assertEq(burned, 0, "999 unites retirees pour 0 part");
    }
}
