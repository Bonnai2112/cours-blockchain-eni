import {
  useChainId,
  useConnect,
  useConnection,
  useConnectors,
  useDisconnect,
  useSwitchChain,
} from "wagmi";
import { hardhat } from "wagmi/chains";

import { decodeError } from "../lib/errors";

/** Connexion du wallet + détection et changement de réseau. */
export function ConnectButton() {
  const { address, chainId, isConnected } = useConnection();
  const appChainId = useChainId(); // chaîne configurée côté dApp
  const connectors = useConnectors();
  const connect = useConnect();
  const disconnect = useDisconnect();
  const switchChain = useSwitchChain();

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

  const wrongNetwork = chainId !== appChainId;

  return (
    <div className="row">
      <span className="mono">{address}</span>
      {wrongNetwork ? (
        <>
          <span className="error">Mauvais réseau (chainId {chainId})</span>
          <button
            onClick={() => switchChain.mutate({ chainId: hardhat.id })}
            disabled={switchChain.isPending}
          >
            Passer sur Hardhat (31337)
          </button>
        </>
      ) : (
        <span className="ok">Réseau : Hardhat local</span>
      )}
      <button className="secondary" onClick={() => disconnect.mutate()}>
        Déconnecter
      </button>
      {switchChain.error && <span className="error">{decodeError(switchChain.error)}</span>}
    </div>
  );
}
