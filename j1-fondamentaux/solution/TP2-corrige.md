# Corrigé TP2 – Explorateur

> Les valeurs exactes changent à chaque bloc : le corrigé porte sur **l’interprétation** des champs.

## Partie A – Bloc

- **Block Height** : numéro du bloc (hauteur dans la chaîne).
- **Timestamp** : horodatage fixé par le proposeur, contraint par le slot.
- **Proposed On** : depuis le Merge (septembre 2022), Ethereum fonctionne en **slots de 12 secondes** regroupés en **epochs de 32 slots** ; un validateur tiré au sort propose le bloc du slot. → Étape 4 : l’écart entre deux blocs consécutifs vaut 12 s (ou un multiple de 12 s si un slot a été manqué).
- **Fee Recipient** : adresse qui reçoit les pourboires (priority fees) — souvent un *builder* ou un validateur.
- **Gas Used / Gas Limit** : la limite de gas par bloc borne le travail de l’EVM ; la *base fee* monte si le bloc précédent était rempli au-delà de la cible (50 %), baisse sinon (EIP-1559).
- **Burnt Fees** : `base fee × gas utilisé` est **détruit** (brûlé), pas versé au validateur.
- **Parent Hash** : le hash du bloc précédent est inclus dans l’en-tête → modifier un bloc ancien changerait son hash, donc tous les suivants : c’est le **chaînage** qui rend les modifications détectables.

## Partie B – Transaction

- **Status** : Success / Fail.
- **From** : toujours un **compte externe (EOA)** qui a signé la transaction (ECDSA secp256k1).
- **To** : un EOA (transfert) ou un contrat (appel) ; vide pour un déploiement.
- **Nonce** : compteur de transactions de l’émetteur ; empêche le **rejeu** et impose l’ordre.
- **Txn Type** : 0 (legacy), 2 (EIP-1559, le plus courant), 3 (blob, EIP-4844), 4 (EIP-7702).
- **Étape 7** : `Transaction Fee = Gas Usage × effective gas price`, avec `effective gas price = base fee + priority fee` (plafonné par *Max Fee*). Un transfert simple d’ETH consomme exactement **21 000** gas.
- **Étape 8** : les 4 premiers octets de *Input Data* sont le **sélecteur de fonction** = 4 premiers octets de `keccak256("nomFonction(types)")`, ex. `0xa9059cbb` = `transfer(address,uint256)`. La suite est l’encodage ABI des arguments.

## Partie C – Contrat WETH

- « Contract Source Code Verified » : l’explorateur a recompilé le source fourni et obtenu le **même bytecode** que celui déployé → on peut faire confiance au code affiché (pas à son innocuité !).
- Compilateur : Solidity 0.4.x (contrat de 2017) → pas d’arithmétique vérifiée ; ne pas reproduire ce style.
- `name` = « Wrapped Ether », `symbol` = « WETH », `decimals` = 18.
- **Lectures gratuites** : appels `eth_call` exécutés localement par un nœud, sans transaction, sans signature, sans modification d’état.
- **Événements** : *topic 0* = `keccak256("Transfer(address,address,uint256)")` ; topics 1 et 2 = paramètres `indexed` (from, to) ; *data* = paramètres non indexés (montant). Les événements ne sont **pas lisibles par les contrats** : ils servent aux applications hors chaîne (dApp, indexeurs).

## Partie D – Sepolia

- Testnet public de développement : mêmes règles que le mainnet, mais l’ETH est distribué gratuitement par des **faucets** → aucune valeur économique, aucune rareté.
- Moins de transactions, *base fee* généralement beaucoup plus faible.

## Questions de synthèse

- **Q1** : l’émetteur (*From*) paie tout. La part `base fee × gas` est brûlée ; la part `priority fee × gas` va au *Fee Recipient*.
- **Q2** : le nonce ordonne les transactions d’un compte et interdit de rejouer deux fois la même transaction signée.
- **Q3** : le chaînage des hash (Parent Hash), la racine d’état / de transactions dans l’en-tête et le consensus : réécrire l’histoire supposerait de contrôler une majorité des validateurs (avec perte de leur mise en PoS) et serait visible de tous les nœuds.
- **Q4** : le *revert* annule les effets de la transaction, mais le travail de calcul effectué par les validateurs jusqu’au *revert* a été consommé : le gas utilisé est payé.
- **Q5** : on voit toutes les adresses, montants, contrats appelés et l’historique complet de chaque adresse (**pseudonymat**, pas anonymat) ; on ne voit pas l’identité civile, sauf si une adresse est reliée à une personne (plateforme d’échange avec KYC, nom ENS, réutilisation d’adresse).
