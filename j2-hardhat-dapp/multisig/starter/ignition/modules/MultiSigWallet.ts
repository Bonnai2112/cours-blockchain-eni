import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

/**
 * TP7 – Module de déploiement du MultiSigWallet.
 */
export default buildModule("MultiSigWalletModule", (m) => {
  // TODO 1 : owners = les comptes 0, 1 et 2 du nœud  (m.getAccount(i))
  // TODO 2 : threshold = m.getParameter("threshold", 2n)
  // TODO 3 : initialFunds = m.getParameter("initialFunds", parseEther("5"))
  // TODO 4 : const wallet = m.contract("MultiSigWallet", [owners, threshold]);
  // TODO 5 : m.send("FundWallet", wallet, initialFunds);
  // TODO 6 : return { wallet };
  return {};
});
