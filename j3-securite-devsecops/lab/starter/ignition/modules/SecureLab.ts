import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

/**
 * Déploie UNIQUEMENT des contrats corrigés (jamais contracts/vulnerable/).
 * Utilisé par le job `deploy` de la CI, qui ne s'exécute que si tous les contrôles sont verts.
 * Sur un réseau public, un seul compte est configuré : on l'utilise pour les 3 propriétaires
 * de démonstration via des paramètres (voir ignition/parameters.testnet.json).
 */
export default buildModule("SecureLabModule", (m) => {
  const owner1 = m.getParameter("owner1", m.getAccount(0));
  const owner2 = m.getParameter("owner2", m.getAccount(1));
  const owner3 = m.getParameter("owner3", m.getAccount(2));
  const threshold = m.getParameter("threshold", 2n);

  const multisig = m.contract("MultiSigWallet", [[owner1, owner2, owner3], threshold]);
  const bank = m.contract("SafeBank");

  return { multisig, bank };
});
