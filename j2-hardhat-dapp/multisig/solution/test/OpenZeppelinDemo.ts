import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { network } from "hardhat";
import { getAddress, keccak256, parseEther, toHex } from "viem";

// Démo du matin : OpenZeppelin v5 (ERC-20 + AccessControl, ERC-721 + Ownable)
describe("Démo OpenZeppelin", async function () {
  const { viem } = await network.create();
  const [admin, student] = await viem.getWalletClients();

  it("EduToken : seul MINTER_ROLE peut minter", async function () {
    const token = await viem.deployContract("EduToken", [admin.account.address]);
    await token.write.mint([student.account.address, parseEther("100")]);
    assert.equal(await token.read.balanceOf([student.account.address]), parseEther("100"));

    await viem.assertions.revertWithCustomErrorWithArgs(
      token.write.mint([student.account.address, 1n], { account: student.account }),
      token,
      "AccessControlUnauthorizedAccount",
      [getAddress(student.account.address), keccak256(toHex("MINTER_ROLE"))],
    );
  });

  it("EduBadge : seul l'owner décerne un badge ; tokenURI = baseURI + id", async function () {
    const badge = await viem.deployContract("EduBadge", [admin.account.address, "ipfs://bafy-demo/"]);
    await badge.write.award([student.account.address]);
    assert.equal(getAddress(await badge.read.ownerOf([0n])), getAddress(student.account.address));
    assert.equal(await badge.read.tokenURI([0n]), "ipfs://bafy-demo/0");

    await viem.assertions.revertWithCustomErrorWithArgs(
      badge.write.award([student.account.address], { account: student.account }),
      badge,
      "OwnableUnauthorizedAccount",
      [getAddress(student.account.address)],
    );
  });
});
