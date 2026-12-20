import { BaseError, UserRejectedRequestError } from "viem";

/** Traductions des custom errors du MultiSigWallet (voir le contrat). */
export const messages: Record<string, (args: readonly unknown[]) => string> = {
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

/** Transforme n'importe quelle erreur (wagmi, viem, wallet) en message lisible. */
export function decodeError(error: unknown): string {
  if (!(error instanceof BaseError)) {
    return error instanceof Error ? error.message : String(error);
  }

  if (error.walk((e) => e instanceof UserRejectedRequestError)) {
    return "Transaction refusée dans le wallet.";
  }

  // TODO 7 (TP8 étape 7) : décoder les custom errors du contrat.
  //  - remonter la chaîne des causes avec error.walk(...) jusqu'à une
  //    instance de ContractFunctionRevertedError (import depuis "viem") ;
  //  - lire revert.data?.errorName et revert.data?.args ;
  //  - si le nom est dans `messages`, renvoyer `${name} – ${messages[name](args)}`.

  return error.shortMessage;
}
