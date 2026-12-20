import { useState, type FormEvent } from "react";

/** ÉCRITURE : soumettre une nouvelle transaction (signature dans le wallet). */
export function SubmitForm() {
  const [to, setTo] = useState("");
  const [amount, setAmount] = useState("0.1");

  // TODO 4 (TP8 étape 4) : écrire dans le contrat.
  //  - const submit = useWriteContract();
  //  - const receipt = useWaitForTransactionReceipt({ hash: submit.data });
  //  - dans onSubmit : valider l'adresse (isAddress) et le montant (parseEther),
  //    puis submit.mutate({ ...multiSigWallet, functionName: "submitTransaction",
  //                         args: [to, value, "0x"] })
  //  - afficher l'état (signature… / minage… / succès) et decodeError(submit.error).
  //  Inspirez-vous de DepositForm.tsx, déjà complet.
  function onSubmit(e: FormEvent) {
    e.preventDefault();
    alert(`TODO : soumettre ${amount} ETH vers ${to}`);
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
          <button type="submit">Soumettre</button>
        </div>
      </form>
    </section>
  );
}
