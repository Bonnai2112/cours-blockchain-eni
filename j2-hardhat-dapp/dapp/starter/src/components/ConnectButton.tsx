import { useConnect, useConnection, useConnectors, useDisconnect } from "wagmi";

import { decodeError } from "../lib/errors";

/** Connexion du wallet + détection et changement de réseau. */
export function ConnectButton() {
  const { address, isConnected } = useConnection();
  const connectors = useConnectors();
  const connect = useConnect();
  const disconnect = useDisconnect();

  if (!isConnected) {
    return (
      <div className="row">
        {connectors.map((connector) => (
          <button
            key={connector.uid}
            onClick={() => connect.mutate({ connector })}
            disabled={connect.isPending}
          >
            Connecter {connector.name}
          </button>
        ))}
        {connect.error && <span className="error">{decodeError(connect.error)}</span>}
      </div>
    );
  }

  // TODO 2 (TP8 étape 2) : détecter le mauvais réseau.
  //  - récupérer `chainId` depuis useConnection() (chaîne du wallet)
  //    et useChainId() (chaîne configurée côté dApp) ;
  //  - s'ils diffèrent, afficher « Mauvais réseau » et un bouton qui appelle
  //    useSwitchChain().mutate({ chainId: hardhat.id })  (hardhat : "wagmi/chains").

  return (
    <div className="row">
      <span className="mono">{address}</span>
      <button className="secondary" onClick={() => disconnect.mutate()}>
        Déconnecter
      </button>
    </div>
  );
}
