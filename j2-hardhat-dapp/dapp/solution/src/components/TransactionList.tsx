import { formatEther, zeroAddress } from "viem";
import {
  useConnection,
  useReadContract,
  useReadContracts,
  useWaitForTransactionReceipt,
  useWriteContract,
} from "wagmi";

import { multiSigWallet } from "../contracts";
import { decodeError } from "../lib/errors";

type Action = "confirmTransaction" | "revokeConfirmation" | "executeTransaction";

/** Liste des transactions + actions confirmer / révoquer / exécuter. */
export function TransactionList() {
  const { address } = useConnection();
  const account = address ?? zeroAddress;

  const { data: count } = useReadContract({
    ...multiSigWallet,
    functionName: "getTransactionCount",
  });
  const { data: threshold } = useReadContract({ ...multiSigWallet, functionName: "threshold" });

  const ids = Array.from({ length: Number(count ?? 0n) }, (_, i) => BigInt(i));

  // Pour chaque transaction : son contenu ET « ai-je confirmé ? »
  const { data: rows } = useReadContracts({
    contracts: ids.flatMap((id) => [
      { ...multiSigWallet, functionName: "getTransaction", args: [id] } as const,
      { ...multiSigWallet, functionName: "isConfirmed", args: [id, account] } as const,
    ]),
    allowFailure: false,
  });

  const action = useWriteContract();
  const receipt = useWaitForTransactionReceipt({ hash: action.data });
  const busy = action.isPending || receipt.isLoading;

  function run(functionName: Action, id: bigint) {
    action.mutate({ ...multiSigWallet, functionName, args: [id] });
  }

  return (
    <section className="card">
      <h2>Transactions ({ids.length})</h2>
      {action.error && <p className="error">{decodeError(action.error)}</p>}
      {receipt.isSuccess && <p className="ok">Action minée au bloc {receipt.data.blockNumber.toString()}.</p>}
      <table>
        <thead>
          <tr>
            <th>#</th>
            <th>Destinataire</th>
            <th>Montant</th>
            <th>Confirmations</th>
            <th>Statut / actions</th>
          </tr>
        </thead>
        <tbody>
          {ids.map((id, i) => {
            const tx = rows?.[i * 2] as
              | readonly [`0x${string}`, bigint, `0x${string}`, boolean, bigint]
              | undefined;
            const confirmedByMe = rows?.[i * 2 + 1] as boolean | undefined;
            if (!tx) return null;
            const [to, value, , executed, numConfirmations] = tx;
            return (
              <tr key={id.toString()}>
                <td>{id.toString()}</td>
                <td className="mono">{to}</td>
                <td>{formatEther(value)} ETH</td>
                <td>
                  {numConfirmations.toString()} / {threshold?.toString() ?? "?"}
                </td>
                <td>
                  {executed ? (
                    <span className="ok">Exécutée</span>
                  ) : (
                    <div className="row">
                      {confirmedByMe ? (
                        <button className="secondary" disabled={busy} onClick={() => run("revokeConfirmation", id)}>
                          Révoquer
                        </button>
                      ) : (
                        <button disabled={busy} onClick={() => run("confirmTransaction", id)}>
                          Confirmer
                        </button>
                      )}
                      {/* Volontairement toujours cliquable : on laisse le contrat
                          refuser et on affiche l'erreur décodée. */}
                      <button disabled={busy} onClick={() => run("executeTransaction", id)}>
                        Exécuter
                      </button>
                    </div>
                  )}
                </td>
              </tr>
            );
          })}
        </tbody>
      </table>
    </section>
  );
}
