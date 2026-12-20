import { multiSigWalletAddress } from "./address";
import { multiSigWalletAbi } from "./multiSigWalletAbi";

/** Objet { address, abi } réutilisable dans tous les hooks wagmi. */
export const multiSigWallet = {
  address: multiSigWalletAddress,
  abi: multiSigWalletAbi,
} as const;
