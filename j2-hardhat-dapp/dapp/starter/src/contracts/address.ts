import { getAddress, type Address } from "viem";

// Adresse déterministe du 1er contrat déployé par le compte #0 d'un nœud
// Hardhat fraîchement lancé. Surchargez-la via VITE_MULTISIG_ADDRESS.
const DEFAULT_ADDRESS = "0x5FbDB2315678afecb367f032d93F642f64180aa3";

export const multiSigWalletAddress: Address = getAddress(
  import.meta.env.VITE_MULTISIG_ADDRESS ?? DEFAULT_ADDRESS,
);
