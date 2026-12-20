import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { network } from "hardhat";
import { encodeFunctionData, getAddress, parseEther, zeroAddress } from "viem";

describe("MultiSigWallet", async function () {
  // Une connexion = une blockchain simulée isolée (EDR) pour ce fichier.
  const { viem, networkHelpers } = await network.create();
  const publicClient = await viem.getPublicClient();
  const [alice, bob, carol, mallory] = await viem.getWalletClients();

  const owners = [alice.account.address, bob.account.address, carol.account.address];
  const THRESHOLD = 2n;

  // Fixture nommée (obligatoire pour que loadFixture puisse la mettre en cache).
  async function deployWalletFixture() {
    const wallet = await viem.deployContract("MultiSigWallet", [owners, THRESHOLD]);
    const target = await viem.deployContract("Target");
    // On approvisionne le portefeuille avec 10 ETH.
    await alice.sendTransaction({ to: wallet.address, value: parseEther("10") });
    return { wallet, target };
  }

  describe("Déploiement", function () {
    it("enregistre les propriétaires et le seuil", async function () {
      const { wallet } = await networkHelpers.loadFixture(deployWalletFixture);

      const onChainOwners = await wallet.read.getOwners();
      assert.deepEqual(onChainOwners.map((a) => getAddress(a)), owners.map((a) => getAddress(a)));
      assert.equal(await wallet.read.threshold(), THRESHOLD);
      assert.equal(await wallet.read.isOwner([bob.account.address]), true);
      assert.equal(await wallet.read.isOwner([mallory.account.address]), false);
    });

    it("refuse un seuil nul ou supérieur au nombre de propriétaires", async function () {
      // Contrat de référence : sert uniquement à fournir l'ABI des erreurs.
      const ref = await viem.deployContract("MultiSigWallet", [owners, 1n]);
      await viem.assertions.revertWithCustomError(
        viem.deployContract("MultiSigWallet", [owners, 0n]),
        ref,
        "InvalidThreshold",
      );
      await viem.assertions.revertWithCustomError(
        viem.deployContract("MultiSigWallet", [owners, 4n]),
        ref,
        "InvalidThreshold",
      );
    });

    it("refuse une liste vide, l'adresse zéro et les doublons", async function () {
      const ref = await viem.deployContract("MultiSigWallet", [owners, 1n]);
      await viem.assertions.revertWithCustomError(
        viem.deployContract("MultiSigWallet", [[], 1n]),
        ref,
        "InvalidOwner",
      );
      await viem.assertions.revertWithCustomError(
        viem.deployContract("MultiSigWallet", [[alice.account.address, zeroAddress], 1n]),
        ref,
        "InvalidOwner",
      );
      await viem.assertions.revertWithCustomErrorWithArgs(
        viem.deployContract("MultiSigWallet", [[alice.account.address, alice.account.address], 1n]),
        ref,
        "DuplicateOwner",
        [getAddress(alice.account.address)],
      );
    });
  });

  describe("Dépôt", function () {
    it("émet Deposit et met à jour le solde", async function () {
      const { wallet } = await networkHelpers.loadFixture(deployWalletFixture);
      const amount = parseEther("1");

      await viem.assertions.emitWithArgs(
        mallory.sendTransaction({ to: wallet.address, value: amount }),
        wallet,
        "Deposit",
        [getAddress(mallory.account.address), amount, parseEther("11")],
      );
      assert.equal(await publicClient.getBalance({ address: wallet.address }), parseEther("11"));
    });
  });

  describe("Soumission / confirmation / révocation", function () {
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

    it("soumet une transaction et émet SubmitTransaction", async function () {
      const { wallet } = await networkHelpers.loadFixture(deployWalletFixture);
      const value = parseEther("1");

      await viem.assertions.emitWithArgs(
        wallet.write.submitTransaction([carol.account.address, value, "0x"]),
        wallet,
        "SubmitTransaction",
        [getAddress(alice.account.address), 0n, getAddress(carol.account.address), value, "0x"],
      );
      assert.equal(await wallet.read.getTransactionCount(), 1n);

      const [to, txValue, data, executed, numConfirmations] = await wallet.read.getTransaction([0n]);
      assert.equal(getAddress(to), getAddress(carol.account.address));
      assert.equal(txValue, value);
      assert.equal(data, "0x");
      assert.equal(executed, false);
      assert.equal(numConfirmations, 0n);
    });

    it("confirme, refuse la double confirmation, puis révoque", async function () {
      const { wallet } = await networkHelpers.loadFixture(deployWalletFixture);
      await wallet.write.submitTransaction([carol.account.address, 1n, "0x"]);

      await viem.assertions.emitWithArgs(
        wallet.write.confirmTransaction([0n], { account: bob.account }),
        wallet,
        "ConfirmTransaction",
        [getAddress(bob.account.address), 0n],
      );
      assert.equal(await wallet.read.isConfirmed([0n, bob.account.address]), true);

      await viem.assertions.revertWithCustomErrorWithArgs(
        wallet.write.confirmTransaction([0n], { account: bob.account }),
        wallet,
        "TxAlreadyConfirmed",
        [0n],
      );

      await viem.assertions.emitWithArgs(
        wallet.write.revokeConfirmation([0n], { account: bob.account }),
        wallet,
        "RevokeConfirmation",
        [getAddress(bob.account.address), 0n],
      );
      const [, , , , numConfirmations] = await wallet.read.getTransaction([0n]);
      assert.equal(numConfirmations, 0n);

      await viem.assertions.revertWithCustomErrorWithArgs(
        wallet.write.revokeConfirmation([0n], { account: bob.account }),
        wallet,
        "TxNotConfirmed",
        [0n],
      );
    });

    it("refuse une transaction inexistante", async function () {
      const { wallet } = await networkHelpers.loadFixture(deployWalletFixture);
      await viem.assertions.revertWithCustomErrorWithArgs(
        wallet.write.confirmTransaction([42n]),
        wallet,
        "TxDoesNotExist",
        [42n],
      );
    });
  });

  describe("Exécution", function () {
    it("refuse d'exécuter sans assez de confirmations", async function () {
      const { wallet } = await networkHelpers.loadFixture(deployWalletFixture);
      await wallet.write.submitTransaction([carol.account.address, 1n, "0x"]);
      await wallet.write.confirmTransaction([0n]);

      await viem.assertions.revertWithCustomErrorWithArgs(
        wallet.write.executeTransaction([0n]),
        wallet,
        "NotEnoughConfirmations",
        [1n, 2n],
      );
    });

    it("transfère l'ETH une fois le seuil atteint", async function () {
      const { wallet } = await networkHelpers.loadFixture(deployWalletFixture);
      const value = parseEther("3");
      await wallet.write.submitTransaction([mallory.account.address, value, "0x"]);
      await wallet.write.confirmTransaction([0n]);
      await wallet.write.confirmTransaction([0n], { account: bob.account });

      await viem.assertions.balancesHaveChanged(
        wallet.write.executeTransaction([0n], { account: carol.account }),
        [
          { address: wallet.address, amount: -value },
          { address: mallory.account.address, amount: value },
        ],
      );

      const [, , , executed] = await wallet.read.getTransaction([0n]);
      assert.equal(executed, true);

      // Pas de double exécution
      await viem.assertions.revertWithCustomErrorWithArgs(
        wallet.write.executeTransaction([0n]),
        wallet,
        "TxAlreadyExecuted",
        [0n],
      );
    });

    it("appelle un contrat avec des données (calldata) et émet ExecuteTransaction", async function () {
      const { wallet, target } = await networkHelpers.loadFixture(deployWalletFixture);
      const data = encodeFunctionData({
        abi: target.abi,
        functionName: "setValue",
        args: [123n],
      });
      await wallet.write.submitTransaction([target.address, 5n, data]);
      await wallet.write.confirmTransaction([0n]);
      await wallet.write.confirmTransaction([0n], { account: carol.account });

      await viem.assertions.emitWithArgs(
        wallet.write.executeTransaction([0n], { account: bob.account }),
        wallet,
        "ExecuteTransaction",
        [getAddress(bob.account.address), 0n],
      );
      assert.equal(await target.read.value(), 123n);
      assert.equal(await target.read.received(), 5n);
    });

    it("annule tout si l'appel échoue (TxFailed)", async function () {
      const { wallet, target } = await networkHelpers.loadFixture(deployWalletFixture);
      const data = encodeFunctionData({ abi: target.abi, functionName: "alwaysReverts" });
      await wallet.write.submitTransaction([target.address, 0n, data]);
      await wallet.write.confirmTransaction([0n]);
      await wallet.write.confirmTransaction([0n], { account: bob.account });

      await viem.assertions.revertWithCustomErrorWithArgs(
        wallet.write.executeTransaction([0n]),
        wallet,
        "TxFailed",
        [0n],
      );
      // Le revert annule aussi `executed = true`
      const [, , , executed] = await wallet.read.getTransaction([0n]);
      assert.equal(executed, false);
    });

    it("résiste à la réentrance (nonReentrant + CEI)", async function () {
      const attacker = await viem.deployContract("ReentrantOwner");
      const wallet = await viem.deployContract("MultiSigWallet", [
        [attacker.address, alice.account.address],
        2n,
      ]);
      await attacker.write.setWallet([wallet.address]);
      await alice.sendTransaction({ to: wallet.address, value: parseEther("2") });

      // L'attaquant se fait envoyer 1 ETH et tente de ré-exécuter à la réception.
      await attacker.write.submit([attacker.address, parseEther("1")]);
      await attacker.write.confirm([0n]);
      await wallet.write.confirmTransaction([0n]);

      // L'appel ré-entrant échoue => l'appel externe échoue => TxFailed.
      await viem.assertions.revertWithCustomErrorWithArgs(
        attacker.write.execute([0n]),
        wallet,
        "TxFailed",
        [0n],
      );
      assert.equal(await publicClient.getBalance({ address: wallet.address }), parseEther("2"));
    });
  });

  describe("Événements (lecture des logs)", function () {
    it("retrouve l'historique des SubmitTransaction", async function () {
      const { wallet } = await networkHelpers.loadFixture(deployWalletFixture);
      const fromBlock = await publicClient.getBlockNumber();
      for (let i = 1n; i <= 3n; i++) {
        await wallet.write.submitTransaction([carol.account.address, i, "0x"]);
      }
      const events = await publicClient.getContractEvents({
        address: wallet.address,
        abi: wallet.abi,
        eventName: "SubmitTransaction",
        fromBlock,
        strict: true,
      });
      assert.equal(events.length, 3);
      assert.deepEqual(events.map((e) => e.args.txId), [0n, 1n, 2n]);
    });
  });
});
