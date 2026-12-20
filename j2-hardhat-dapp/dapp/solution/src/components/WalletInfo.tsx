import { formatEther } from "viem";
import { useBalance, useReadContracts } from "wagmi";

import { multiSigWallet } from "../contracts";

/** LECTURES : propriétaires, seuil et solde (aucune signature requise). */
export function WalletInfo() {
  // Plusieurs lectures groupées en un seul appel multicall-like.
  const { data, isPending, error } = useReadContracts({
    contracts: [
      { ...multiSigWallet, functionName: "getOwners" },
      { ...multiSigWallet, functionName: "threshold" },
    ],
    allowFailure: false,
  });
  const balance = useBalance({ address: multiSigWallet.address });

  if (isPending) return <section className="card">Chargement…</section>;
  if (error) {
    return (
      <section className="card warning">
        <p className="error">Contrat illisible : est-il déployé sur le nœud local ?</p>
        <p className="mono">{error.message.split("\n")[0]}</p>
      </section>
    );
  }

  const [owners, threshold] = data;

  return (
    <section className="card">
      <h2>Portefeuille multisig</h2>
      <p>
        Adresse : <span className="mono">{multiSigWallet.address}</span>
      </p>
      <p>
        Solde : <b>{balance.data ? formatEther(balance.data.value) : "…"} ETH</b> — Seuil :{" "}
        <b>
          {threshold.toString()} / {owners.length}
        </b>
      </p>
      <ul>
        {owners.map((owner) => (
          <li key={owner} className="mono">
            {owner}
          </li>
        ))}
      </ul>
    </section>
  );
}
