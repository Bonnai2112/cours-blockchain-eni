import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";
import { parseEther } from "viem";

/**
 * Déploie le MultiSigWallet avec les 3 premiers comptes du nœud comme
 * propriétaires, un seuil de 2, puis l'approvisionne avec 5 ETH.
 *
 * Paramètres surchargeables (voir ignition/parameters/localhost.json) :
 *   - threshold     : nombre de confirmations requises
 *   - initialFunds  : montant (wei) envoyé au portefeuille après déploiement
 */
export default buildModule("MultiSigWalletModule", (m) => {
  const owners = [m.getAccount(0), m.getAccount(1), m.getAccount(2)];
  const threshold = m.getParameter("threshold", 2n);
  const initialFunds = m.getParameter("initialFunds", parseEther("5"));

  const wallet = m.contract("MultiSigWallet", [owners, threshold]);

  // Envoi d'ETH au contrat (déclenche receive() => event Deposit)
  m.send("FundWallet", wallet, initialFunds);

  return { wallet };
});
