import { multiSigWallet } from "../contracts";

/** LECTURES : propriétaires, seuil et solde (aucune signature requise). */
export function WalletInfo() {
  // TODO 3 (TP8 étape 3) : lire l'état du contrat.
  //  - useReadContracts({ contracts: [{ ...multiSigWallet, functionName: "getOwners" },
  //                                   { ...multiSigWallet, functionName: "threshold" }],
  //                      allowFailure: false })
  //  - useBalance({ address: multiSigWallet.address })  -> formatEther(data.value)
  //  - gérer isPending et error (contrat non déployé ?)

  return (
    <section className="card">
      <h2>Portefeuille multisig</h2>
      <p>
        Adresse : <span className="mono">{multiSigWallet.address}</span>
      </p>
      <p>Solde : ? ETH — Seuil : ? / ?</p>
      <p>Propriétaires : TODO</p>
    </section>
  );
}
