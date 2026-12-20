import { useConnection } from "wagmi";

import { ConnectButton } from "./components/ConnectButton";
import { DepositForm } from "./components/DepositForm";
import { EventFeed } from "./components/EventFeed";
import { SubmitForm } from "./components/SubmitForm";
import { TransactionList } from "./components/TransactionList";
import { WalletInfo } from "./components/WalletInfo";

export default function App() {
  const { isConnected } = useConnection();

  return (
    <main>
      <header>
        <h1>MultiSig dApp</h1>
        <ConnectButton />
      </header>
      {/* Les lectures fonctionnent SANS wallet (RPC local). */}
      <WalletInfo />
      {isConnected ? (
        <>
          <DepositForm />
          <SubmitForm />
        </>
      ) : (
        <p className="card">Connectez un wallet pour déposer, proposer ou confirmer.</p>
      )}
      <TransactionList />
      <EventFeed />
    </main>
  );
}
