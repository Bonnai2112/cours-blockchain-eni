/**
 * Client viem « pur » (sans Hardhat) qui pilote le MultiSigWallet déployé
 * par Ignition sur le nœud local (`npx hardhat node`).
 *
 * Lancement :  node scripts/client.ts      (Node ≥ 22.18 exécute le TypeScript)
 *         ou :  npm run client
 */
import { readFileSync } from "node:fs";

import {
  BaseError,
  ContractFunctionRevertedError,
  createPublicClient,
  createWalletClient,
  formatEther,
  http,
  parseEther,
  type Abi,
  type Address,
} from "viem";
import { hardhat } from "viem/chains";

// 1. Adresse et ABI produits par Hardhat (compilation + Ignition)
const deployed = JSON.parse(
  readFileSync("ignition/deployments/chain-31337/deployed_addresses.json", "utf8"),
) as Record<string, Address>;
const walletAddress = deployed["MultiSigWalletModule#MultiSigWallet"];
const { abi } = JSON.parse(
  readFileSync("artifacts/contracts/MultiSigWallet.sol/MultiSigWallet.json", "utf8"),
) as { abi: Abi };

// 2. Clients : lecture (public) et écriture (wallet). Les comptes du nœud
//    Hardhat sont déverrouillés : pas besoin de clé privée ici.
const transport = http("http://127.0.0.1:8545");
const publicClient = createPublicClient({ chain: hardhat, transport });
const [owner0, owner1, , outsider] = await createWalletClient({
  chain: hardhat,
  transport,
}).getAddresses();

function walletFor(account: Address) {
  return createWalletClient({ account, chain: hardhat, transport });
}

async function balance(address: Address) {
  return formatEther(await publicClient.getBalance({ address }));
}

// Simule (eth_call) puis envoie la transaction : la simulation fait remonter
// les custom errors AVANT de payer du gas.
async function write(account: Address, functionName: string, args: unknown[], value?: bigint) {
  const { request, result } = await publicClient.simulateContract({
    account,
    address: walletAddress,
    abi,
    functionName,
    args,
    value,
  });
  const hash = await walletFor(account).writeContract(request);
  const receipt = await publicClient.waitForTransactionReceipt({ hash });
  console.log(`  ${functionName} par ${account.slice(0, 8)}… -> bloc ${receipt.blockNumber}`);
  return result;
}

console.log(`MultiSigWallet : ${walletAddress}`);
console.log(`Seuil : ${await publicClient.readContract({ address: walletAddress, abi, functionName: "threshold" })}`);
console.log(`Solde initial : ${await balance(walletAddress)} ETH`);

// 3. Dépôt de 1 ETH (transfert simple => receive() => Deposit)
const depositHash = await walletFor(owner0).sendTransaction({
  to: walletAddress,
  value: parseEther("1"),
});
await publicClient.waitForTransactionReceipt({ hash: depositHash });
console.log(`Après dépôt : ${await balance(walletAddress)} ETH`);

// 4. Soumission d'un paiement de 0,5 ETH vers `outsider`
const txId = (await write(owner0, "submitTransaction", [outsider, parseEther("0.5"), "0x"])) as bigint;
console.log(`Transaction soumise, txId = ${txId}`);

// 5. Tentative d'exécution prématurée : on décode la custom error
try {
  await write(owner0, "executeTransaction", [txId]);
} catch (err) {
  if (err instanceof BaseError) {
    const revert = err.walk((e) => e instanceof ContractFunctionRevertedError);
    if (revert instanceof ContractFunctionRevertedError) {
      console.log(`  Refusé comme prévu : ${revert.data?.errorName}(${revert.data?.args?.join(", ")})`);
    }
  }
}

// 6. Deux confirmations puis exécution
await write(owner0, "confirmTransaction", [txId]);
await write(owner1, "confirmTransaction", [txId]);
const before = await balance(outsider);
await write(owner1, "executeTransaction", [txId]);
console.log(`Destinataire : ${before} -> ${await balance(outsider)} ETH`);
console.log(`Solde final du multisig : ${await balance(walletAddress)} ETH`);

// 7. Historique via les événements
const logs = await publicClient.getContractEvents({
  address: walletAddress,
  abi,
  fromBlock: 0n,
});
console.log("Événements :", logs.map((l) => (l as unknown as { eventName: string }).eventName).join(", "));
