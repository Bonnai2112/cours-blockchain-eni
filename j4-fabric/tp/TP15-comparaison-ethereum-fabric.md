# TP15 – Ethereum ou Fabric ? Même besoin, deux architectures

**Durée** : 45 min (25 min en groupe + 20 min de restitution)
**Modalité** : groupes de 3–4, chaque groupe rend une grille argumentée

## Objectifs

- Comparer le `MultiSigWallet` (Solidity, J2–J3) et `asset-approval` (Fabric, J4) sur **le même besoin métier** :
  « un transfert d’actif n’a lieu qu’après l’accord de deux parties ».
- Argumenter un choix d’architecture avec des critères explicites (gouvernance, confidentialité, finalité,
  coûts, sécurité, compétences), dans la continuité de l’atelier « blockchain ou pas ? » de J1.

## Prérequis

- Code de J2 (`MultiSigWallet`) et de J4 (`asset-approval`) sous les yeux.
- Notes de J3 sur les vulnérabilités (réentrance, contrôle d’accès…).

## Étapes

1. **(5 min)** Chaque groupe tire un **scénario client** :
   - A. Deux banques partenaires transfèrent la propriété de lots d’obligations tokenisées ; régulateur observateur.
   - B. Une DAO d’associations gère une trésorerie commune en stablecoins avec des donateurs du monde entier.
   - C. Un consortium de 5 industriels trace des pièces aéronautiques ; un transfert exige l’accord du vendeur et de l’acheteur.
   - D. Une start-up veut un « coffre partagé » entre cofondateurs pour des NFT de collection.
2. **(15 min)** Remplissez la grille ci-dessous pour **les deux** technologies (une phrase argumentée par case,
   avec un renvoi au code quand c’est possible : nom de fonction, de modifier, de politique…).
3. **(5 min)** Rédigez une recommandation pour votre scénario (3 phrases max) et les **conditions** qui la feraient changer.
4. **(20 min, collectif)** Restitution : 3 min par groupe, le formateur complète le corrigé au tableau.

## Grille à compléter

| # | Critère | Ethereum – `MultiSigWallet` | Fabric – `asset-approval` |
|---|---|---|---|
| 1 | Qui peut lire les données ? | | |
| 2 | Qui peut soumettre une transaction ? Comment est-il identifié ? | | |
| 3 | Comment est exprimé « 2 approbations » ? Où est-ce vérifié ? | | |
| 4 | Qui valide / ordonne les transactions ? Modèle de confiance | | |
| 5 | Finalité (quand le transfert est-il définitif ?) | | |
| 6 | Ordre d’exécution : *order-execute* ou *execute-order-validate* ? Conséquences | | |
| 7 | Coût d’une transaction, qui le paie ? | | |
| 8 | Confidentialité entre participants | | |
| 9 | Mise à jour du code (bug découvert en production) | | |
| 10 | Principales vulnérabilités à surveiller | | |
| 11 | Gouvernance : ajouter un participant | | |
| 12 | Outillage, langages, compétences de l’équipe | | |
| 13 | Interopérabilité / actif natif (crypto-monnaie, tokens) | | |

## Critères de réussite

- Chaque case contient un **argument** (pas un mot-clé) et, si possible, un renvoi au code ou à la configuration.
- La recommandation cite au moins deux critères décisifs pour le scénario et une condition de remise en cause.

## Pour aller plus loin

- Une 3ᵉ voie : chaîne EVM permissionnée (par ex. Hyperledger Besu en mode privé avec permissionnement). Qu’est-ce
  qu’elle reprend de chaque modèle ?
- Comment ancrer périodiquement un condensat (hash) de l’état Fabric sur une chaîne publique, et pourquoi le faire ?

