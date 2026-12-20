/**
 * Exporte l'ABI compilée du MultiSigWallet sous forme de module TypeScript
 * `as const` (indispensable pour l'inférence de types de wagmi/viem).
 *
 * Usage : node scripts/export-abi.ts <fichier-de-sortie.ts>
 *   ex.   node scripts/export-abi.ts ../../dapp/starter/src/contracts/multiSigWalletAbi.ts
 */
import { readFileSync, writeFileSync } from "node:fs";

const out = process.argv[2];
if (out === undefined) {
  console.error("Usage : node scripts/export-abi.ts <fichier-de-sortie.ts>");
  process.exit(1);
}

const { abi } = JSON.parse(
  readFileSync("artifacts/contracts/MultiSigWallet.sol/MultiSigWallet.json", "utf8"),
);

writeFileSync(
  out,
  `// Fichier généré par multisig/scripts/export-abi.ts – ne pas modifier à la main.\n` +
    `export const multiSigWalletAbi = ${JSON.stringify(abi, null, 2)} as const;\n`,
);
console.log(`ABI écrite dans ${out}`);
