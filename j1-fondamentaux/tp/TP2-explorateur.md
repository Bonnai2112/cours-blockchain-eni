# TP2 – Lire la blockchain avec un explorateur

| | |
|---|---|
| **Durée** | 30 min (10 min de démo formateur + 20 min de manipulation) |
| **Modalité** | individuel ou en binôme |
| **Prérequis** | navigateur ; notions de transaction, bloc et hachage du Module 1 |
| **Outils** | <https://etherscan.io> (mainnet) et <https://sepolia.etherscan.io> (testnet) |

## Objectifs

- Lire et interpréter les champs d’une **transaction** (statut, from / to, valeur, nonce, gas, frais).
- Lire un **bloc** (hauteur, horodatage, slot, transactions, gas utilisé, *base fee*, frais brûlés, hash parent).
- Consulter un **contrat vérifié** (code source, ABI, lecture de l’état via *Read Contract*).
- Repérer les **événements** (*logs*) émis par une transaction.

> Un explorateur est un **site web centralisé** qui indexe la blockchain : il est pratique mais ce n’est pas « la » blockchain. Ce qu’il affiche peut être vérifié auprès de n’importe quel nœud.

## Étapes

### Partie A – Un bloc (5 min)

1. Sur <https://etherscan.io>, ouvrir le dernier bloc affiché dans « Latest Blocks ».
2. Relever : *Block Height*, *Timestamp*, *Proposed On* (slot et epoch), nombre de transactions, *Fee Recipient*, *Gas Used* / *Gas Limit*, *Base Fee Per Gas*, *Burnt Fees*.
3. Ouvrir « More Details » : relever *Hash* et *Parent Hash*. Cliquer sur *Parent Hash* : vérifier que l’on arrive sur le bloc de hauteur n − 1.
4. Ouvrir un deuxième bloc récent et calculer l’écart entre les deux horodatages : que remarquez-vous ?

### Partie B – Une transaction (5 min)

5. Depuis le bloc, ouvrir une transaction de type transfert simple d’ETH (champ *Input Data* vide ou `0x`).
6. Relever : *Status*, *From*, *To*, *Value*, *Transaction Fee*, *Gas Price*, *Gas Limit & Usage by Txn*, *Gas Fees* (Base / Max / Max Priority), *Burnt & Txn Savings Fees*, *Txn Type*, *Nonce*, *Position In Block*.
7. Vérifier par le calcul : `Transaction Fee = Gas Usage × Gas Price` (effective gas price).
8. Ouvrir maintenant une transaction qui appelle un contrat (champ *Input Data* non vide) : que contiennent les 4 premiers octets de l’*Input Data* ? Utiliser le bouton « Decode Input Data ».

### Partie C – Un contrat vérifié et ses événements (7 min)

9. Rechercher le contrat **WETH** (Wrapped Ether) sur mainnet : `0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2`.
10. Onglet *Contract* : vérifier la mention « Contract Source Code Verified », repérer la version du compilateur et lire le code des fonctions `deposit` et `withdraw` (ancien Solidity 0.4 : on le lit, on ne le recopie pas !).
11. Onglet *Read Contract* : lire `name`, `symbol`, `decimals`, `totalSupply`. Pourquoi ces lectures sont-elles gratuites ?
12. Onglet *Events* (ou une transaction WETH → onglet *Logs*) : identifier un événement `Transfer` ou `Deposit`, ses *topics* (le topic 0 est le hash de la signature de l’événement) et ses données.

### Partie D – Le testnet Sepolia (3 min)

13. Sur <https://sepolia.etherscan.io>, ouvrir un bloc récent : comparer le nombre de transactions et la *base fee* avec le mainnet. Pourquoi l’ETH de Sepolia n’a-t-il pas de valeur ?
14. Noter l’adresse d’un contrat vérifié récent sur Sepolia (*Contracts* → *Verified Contracts*) : vous y publierez peut-être le vôtre au J2.

## Questions de synthèse (à rendre oralement)

- Q1. Qui a payé les frais de la transaction de l’étape 5 ? Quelle partie a été brûlée, quelle partie est allée au proposeur du bloc ?
- Q2. À quoi sert le *nonce* d’une transaction ?
- Q3. Qu’est-ce qui garantit que le contenu d’un bloc ancien n’a pas été modifié ?
- Q4. Pourquoi une transaction peut-elle être incluse dans un bloc avec le statut « Fail » et quand même coûter des frais ?
- Q5. Que voit-on, et que ne voit-on pas, de la vie privée des utilisateurs dans un explorateur ?

## Critères de réussite

- Les relevés des étapes 2, 6 et 11 sont complets.
- Le calcul de l’étape 7 tombe juste (aux arrondis près).
- L’apprenant sait expliquer la différence entre *Gas Limit*, *Gas Used* et *Gas Price*.

## Pour aller plus loin

- Repérer une transaction de **type 3** (blob, EIP-4844) émise par un rollup de couche 2 et observer la section *Blob*.
- Repérer une transaction de **type 4** (EIP-7702, introduite par la mise à jour Pectra de mai 2025) : un compte externe qui délègue son code à un contrat.
- Trouver la méthode appelée dans une transaction non vérifiée grâce au sélecteur de fonction (4byte directory).

Corrigé : [../solution/TP2-corrige.md](../solution/TP2-corrige.md)
