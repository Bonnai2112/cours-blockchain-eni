/** Journal temps réel des événements + rafraîchissement des lectures. */
export function EventFeed() {
  // TODO 8 (TP8 étape 8) : écouter les événements.
  //  - useWatchContractEvent({ ...multiSigWallet, onLogs(logs) { ... } })
  //    (sans eventName : tous les événements ; log.eventName / log.args sont typés)
  //  - empiler une ligne lisible par log dans un useState<string[]>
  //  - appeler useQueryClient().invalidateQueries() pour rafraîchir les lectures.

  return (
    <section className="card">
      <h2>Événements (temps réel)</h2>
      <p>TODO : journal des événements.</p>
    </section>
  );
}
