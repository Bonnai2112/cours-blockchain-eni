/** Liste des transactions + actions confirmer / révoquer / exécuter. */
export function TransactionList() {
  // TODO 5 (TP8 étape 5) : afficher la liste.
  //  - nombre : useReadContract({ ...multiSigWallet, functionName: "getTransactionCount" })
  //  - détail : useReadContracts avec, pour chaque id, getTransaction([id]) et
  //    isConfirmed([id, address])  (address : useConnection())
  //  - colonnes : #, destinataire, montant (formatEther), confirmations / seuil, statut
  //
  // TODO 6 (TP8 étape 6) : actions par ligne.
  //  - un seul useWriteContract() pour confirmTransaction / revokeConfirmation /
  //    executeTransaction ; désactiver les boutons pendant isPending / minage ;
  //  - afficher decodeError(action.error).

  return (
    <section className="card">
      <h2>Transactions</h2>
      <p>TODO : liste des transactions.</p>
    </section>
  );
}
