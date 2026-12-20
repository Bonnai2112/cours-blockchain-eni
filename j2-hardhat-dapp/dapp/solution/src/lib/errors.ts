import {
  BaseError,
  ContractFunctionRevertedError,
  UserRejectedRequestError,
} from "viem";

/** Traductions des custom errors du MultiSigWallet (voir le contrat). */
const messages: Record<string, (args: readonly unknown[]) => string> = {
  NotOwner: () => "Le compte connecté n'est pas propriétaire du multisig.",
  TxDoesNotExist: ([id]) => `La transaction #${id} n'existe pas.`,
  TxAlreadyExecuted: ([id]) => `La transaction #${id} est déjà exécutée.`,
  TxAlreadyConfirmed: ([id]) => `Vous avez déjà confirmé la transaction #${id}.`,
  TxNotConfirmed: ([id]) => `Vous n'avez pas confirmé la transaction #${id}.`,
  NotEnoughConfirmations: ([have, need]) =>
    `Confirmations insuffisantes : ${have} sur ${need} requises.`,
  TxFailed: ([id]) => `L'appel de la transaction #${id} a échoué côté destinataire.`,
  InvalidThreshold: () => "Seuil invalide.",
  InvalidOwner: () => "Propriétaire invalide.",
  DuplicateOwner: ([owner]) => `Propriétaire en double : ${owner}.`,
};

/**
 * Transforme n'importe quelle erreur (wagmi, viem, wallet) en message lisible.
 * viem décode automatiquement les custom errors grâce à l'ABI : on remonte la
 * chaîne des causes avec `walk()` jusqu'à `ContractFunctionRevertedError`.
 */
export function decodeError(error: unknown): string {
  if (!(error instanceof BaseError)) {
    return error instanceof Error ? error.message : String(error);
  }

  if (error.walk((e) => e instanceof UserRejectedRequestError)) {
    return "Transaction refusée dans le wallet.";
  }

  const revert = error.walk((e) => e instanceof ContractFunctionRevertedError);
  if (revert instanceof ContractFunctionRevertedError) {
    const name = revert.data?.errorName;
    if (name !== undefined && name in messages) {
      return `${name} – ${messages[name](revert.data?.args ?? [])}`;
    }
    return revert.reason ?? revert.shortMessage;
  }

  return error.shortMessage;
}
