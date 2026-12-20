import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { network } from "hardhat";
import { getAddress, parseEther } from "viem";

describe("MultiSigWallet", async function () {
  const { viem, networkHelpers } = await network.create();
  const [alice, bob, carol, mallory] = await viem.getWalletClients();

  const owners = [alice.account.address, bob.account.address, carol.account.address];
  const THRESHOLD = 2n;

  async function deployWalletFixture() {
    const wallet = await viem.deployContract("MultiSigWallet", [owners, THRESHOLD]);
    const target = await viem.deployContract("Target");
    await alice.sendTransaction({ to: wallet.address, value: parseEther("10") });
    return { wallet, target };
  }

  // --- Exemples fournis -------------------------------------------------
  it("enregistre les propriétaires et le seuil", async function () {
    const { wallet } = await networkHelpers.loadFixture(deployWalletFixture);
    const onChainOwners = await wallet.read.getOwners();
    assert.deepEqual(onChainOwners.map(getAddress), owners.map(getAddress));
    assert.equal(await wallet.read.threshold(), THRESHOLD);
  });

  it("seul un propriétaire peut soumettre", async function () {
    const { wallet } = await networkHelpers.loadFixture(deployWalletFixture);
    await viem.assertions.revertWithCustomError(
      wallet.write.submitTransaction([mallory.account.address, 1n, "0x"], {
        account: mallory.account,
      }),
      wallet,
      "NotOwner",
    );
  });

  // --- À vous (TP6) -----------------------------------------------------
  // TODO a : le constructeur refuse un seuil de 0 et un seuil > nb d'owners
  //          (InvalidThreshold), l'adresse zéro (InvalidOwner) et un doublon
  //          (DuplicateOwner avec l'adresse en argument)
  // TODO b : un dépôt émet Deposit(sender, amount, balance)  -> emitWithArgs
  // TODO c : submit émet SubmitTransaction ; getTransaction renvoie les bons champs
  // TODO d : confirm / double confirm (TxAlreadyConfirmed) / revoke / TxNotConfirmed
  // TODO e : execute refusé avec NotEnoughConfirmations(1, 2)
  // TODO f : execute après 2 confirmations -> balancesHaveChanged
  //          + TxAlreadyExecuted si on ré-exécute
  // TODO g : appel d'un contrat (Target.setValue) via data = encodeFunctionData(...)
  // TODO h : TxFailed quand la cible revert (Target.alwaysReverts)
  // TODO i (bonus) : réentrance avec contracts/mocks/ReentrantOwner.sol
});
