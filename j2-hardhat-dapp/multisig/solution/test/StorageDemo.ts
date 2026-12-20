import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { network } from "hardhat";
import { hexToString, slice } from "viem";

// Démo « private ≠ secret » (J1 rappel, J2 démo avec viem puis cast storage sur Anvil)
describe("Démo stockage : une variable private reste lisible", async function () {
  const { viem } = await network.create();
  const publicClient = await viem.getPublicClient();

  it("le secret se relit au slot 2 sans aucune clé privée", async function () {
    const coffre = await viem.deployContract("CoffreSecret", ["liberte"]);

    // Équivalent de : cast storage $COFFRE 2
    const slot2 = await publicClient.getStorageAt({ address: coffre.address, slot: "0x2" });
    assert.ok(slot2);

    // Chaîne courte : dernier octet = longueur × 2, texte aligné à gauche.
    const longueur = Number(BigInt(slot2) & 0xffn) / 2;
    assert.equal(longueur, 7);
    assert.equal(hexToString(slice(slot2, 0, longueur)), "liberte");
  });
});
