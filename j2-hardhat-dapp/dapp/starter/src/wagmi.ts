import { http, createConfig } from "wagmi";
import { hardhat } from "wagmi/chains";
import { injected } from "wagmi/connectors";

/**
 * Configuration wagmi :
 *  - une seule chaîne : le nœud Hardhat local (chainId 31337) ;
 *  - un connecteur « injected » : le wallet du navigateur (MetaMask, Rabby…) ;
 *  - un transport HTTP vers le RPC local pour les LECTURES.
 *    Les ÉCRITURES (signatures) passent par le wallet.
 */
export const config = createConfig({
  chains: [hardhat],
  connectors: [injected()],
  transports: {
    [hardhat.id]: http("http://127.0.0.1:8545"),
  },
  // Le nœud local mine instantanément : on interroge souvent.
  pollingInterval: 1_000,
});

// Enregistre le type de la config pour l'inférence dans tous les hooks.
declare module "wagmi" {
  interface Register {
    config: typeof config;
  }
}
