import { useState } from "react";
import { parseEther } from "viem";
import { useSendTransaction, useWaitForTransactionReceipt } from "wagmi";

import { multiSigWallet } from "../contracts";
import { decodeError } from "../lib/errors";

/** Dépôt d'ETH : simple transfert de valeur vers le contrat (receive()). */
export function DepositForm() {
  const [amount, setAmount] = useState("1");
  const send = useSendTransaction();
  const receipt = useWaitForTransactionReceipt({ hash: send.data });

  return (
    <section className="card">
      <h2>Déposer de l'ETH</h2>
      <div className="row">
        <input style={{ maxWidth: 160 }} value={amount} onChange={(e) => setAmount(e.target.value)} />
        <button
          disabled={send.isPending || receipt.isLoading}
          onClick={() => send.mutate({ to: multiSigWallet.address, value: parseEther(amount || "0") })}
        >
          Déposer
        </button>
        {receipt.isSuccess && <span className="ok">Dépôt confirmé.</span>}
        {send.error && <span className="error">{decodeError(send.error)}</span>}
      </div>
    </section>
  );
}
