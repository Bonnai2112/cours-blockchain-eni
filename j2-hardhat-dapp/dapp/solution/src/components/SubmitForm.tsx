import { useState, type FormEvent } from "react";
import { isAddress, parseEther } from "viem";
import { useWaitForTransactionReceipt, useWriteContract } from "wagmi";

import { multiSigWallet } from "../contracts";
import { decodeError } from "../lib/errors";

/** ÉCRITURE : soumettre une nouvelle transaction (signature dans le wallet). */
export function SubmitForm() {
  const [to, setTo] = useState("");
  const [amount, setAmount] = useState("0.1");
  const [formError, setFormError] = useState<string>();

  const submit = useWriteContract();
  const receipt = useWaitForTransactionReceipt({ hash: submit.data });

  function onSubmit(e: FormEvent) {
    e.preventDefault();
    setFormError(undefined);
    if (!isAddress(to)) {
      setFormError("Adresse de destination invalide.");
      return;
    }
    let value: bigint;
    try {
      value = parseEther(amount);
    } catch {
      setFormError("Montant invalide.");
      return;
    }
    submit.mutate({
      ...multiSigWallet,
      functionName: "submitTransaction",
      args: [to, value, "0x"],
    });
  }

  return (
    <section className="card">
      <h2>Proposer un paiement</h2>
      <form onSubmit={onSubmit}>
        <label>
          Destinataire
          <input value={to} onChange={(e) => setTo(e.target.value)} placeholder="0x…" />
        </label>
        <label>
          Montant (ETH)
          <input value={amount} onChange={(e) => setAmount(e.target.value)} />
        </label>
        <div className="row">
          <button type="submit" disabled={submit.isPending || receipt.isLoading}>
            {submit.isPending ? "Signature…" : receipt.isLoading ? "Minage…" : "Soumettre"}
          </button>
          {receipt.isSuccess && <span className="ok">Transaction soumise (bloc {receipt.data.blockNumber.toString()})</span>}
          {formError && <span className="error">{formError}</span>}
          {submit.error && <span className="error">{decodeError(submit.error)}</span>}
        </div>
      </form>
    </section>
  );
}
