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

// TODO 1 : afficher le seuil (publicClient.readContract) et le solde du contrat
// TODO 2 : déposer 1 ETH : walletFor(owner0).sendTransaction({ to, value })
//          puis attendre le reçu (waitForTransactionReceipt)
// TODO 3 : soumettre un paiement de 0,5 ETH vers `outsider` avec write(...)
// TODO 4 : tenter executeTransaction trop tôt et afficher le nom de la custom
//          error (err.walk(e => e instanceof ContractFunctionRevertedError))
// TODO 5 : confirmer avec owner0 et owner1, exécuter, afficher les soldes
// TODO 6 : lister les événements (publicClient.getContractEvents)
void [write, balance, owner1, outsider, parseEther, BaseError, ContractFunctionRevertedError];
