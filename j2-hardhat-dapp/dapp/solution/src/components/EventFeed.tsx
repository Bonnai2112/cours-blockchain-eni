import { useState } from "react";
import { formatEther } from "viem";
import { useQueryClient } from "@tanstack/react-query";
import { useWatchContractEvent } from "wagmi";

import { multiSigWallet } from "../contracts";

/** Journal temps réel des événements + rafraîchissement des lectures. */
export function EventFeed() {
  const [lines, setLines] = useState<string[]>([]);
  const queryClient = useQueryClient();

  // Sans `eventName`, on reçoit TOUS les événements du contrat.
  useWatchContractEvent({
    ...multiSigWallet,
    onLogs(logs) {
      const formatted = logs.map((log) => {
        const block = log.blockNumber?.toString() ?? "?";
        switch (log.eventName) {
          case "Deposit":
            return `#${block} Deposit ${formatEther(log.args.amount ?? 0n)} ETH de ${log.args.sender}`;
          case "SubmitTransaction":
            return `#${block} SubmitTransaction tx ${log.args.txId} vers ${log.args.to}`;
          case "ConfirmTransaction":
            return `#${block} ConfirmTransaction tx ${log.args.txId} par ${log.args.owner}`;
          case "RevokeConfirmation":
            return `#${block} RevokeConfirmation tx ${log.args.txId} par ${log.args.owner}`;
          case "ExecuteTransaction":
            return `#${block} ExecuteTransaction tx ${log.args.txId} par ${log.args.owner}`;
          default:
            return `#${block} autre événement`;
        }
      });
      setLines((prev) => [...formatted.reverse(), ...prev].slice(0, 50));
      // Un événement = l'état a changé : on invalide les lectures en cache.
      void queryClient.invalidateQueries();
    },
  });

  return (
    <section className="card">
      <h2>Événements (temps réel)</h2>
      {lines.length === 0 ? (
        <p>En attente d'événements… (faites un dépôt ou soumettez une transaction)</p>
      ) : (
        <ul className="events mono">
          {lines.map((line, i) => (
            <li key={`${i}-${line}`}>{line}</li>
          ))}
        </ul>
      )}
    </section>
  );
}
