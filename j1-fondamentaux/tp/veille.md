# Activité de veille (compétence C1) – lancement J1, restitution J4

| | |
|---|---|
| **Lancement** | J1, 17h05 – 17h30 (avec le quiz) |
| **Travail** | en autonomie, en binôme, environ 2 h réparties entre J1 et J3 (soirées ou temps libre) |
| **Restitution** | J4 : 5 min de présentation + 2 min de questions par binôme |
| **Livrable** | une fiche de veille (1 à 2 pages, Markdown ou PDF) + 3 slides maximum |

## Objectifs

- Mettre en place une **démarche de veille** technologique et réglementaire structurée (sources, tri, vérification, synthèse).
- Distinguer une information **vérifiée** (source primaire : texte officiel, spécification, annonce de l’équipe de développement) d’une rumeur ou d’un contenu promotionnel.
- Évaluer l’**impact concret** d’une évolution sur un projet de smart contracts ou de registre partagé.

## Consignes

1. Choisir un sujet dans la liste ci-dessous (un sujet par binôme, premier arrivé premier servi ; un sujet hors liste est possible après validation du formateur).
2. Identifier **au moins trois sources**, dont **au moins une source primaire** (texte au Journal officiel de l’UE, EIP/ERC sur `eips.ethereum.org`, blog officiel `blog.ethereum.org`, documentation officielle, communiqué d’une autorité : ESMA, AMF, Commission européenne…).
3. Pour chaque information clé, noter la **date** et le **statut** : proposé / adopté / en test / déployé / en vigueur.
4. Rédiger la fiche selon le plan :
   - Contexte et problème adressé (5 lignes)
   - Ce qui change concrètement (points clés, dates, statut)
   - Impact pour un développeur de smart contracts / un architecte SI
   - Limites, controverses, questions ouvertes
   - Sources (avec date de consultation)
5. Préparer 3 slides au maximum et une démonstration ou un exemple concret si possible (une transaction sur l’explorateur, un extrait de spécification, un article de règlement).
6. Mettre en place un **outil de veille** pérenne et le montrer : flux RSS, alertes, liste de comptes / newsletters suivis, agrégateur.

## Sujets proposés

> Statuts vérifiés début décembre 2026 : à **revérifier** par les binômes, c’est le cœur de l’exercice.

| # | Sujet | Point de départ (statut à confirmer) |
|---|---|---|
| 1 | **MiCA** (règlement UE 2023/1114 sur les marchés de crypto-actifs) | entièrement applicable depuis le 30 décembre 2024 ; la période transitoire des prestataires (PSCA/CASP) a pris fin au plus tard le 1er juillet 2026 : quels agréments, quels impacts pour un émetteur de jetons ? |
| 2 | **eIDAS 2 et portefeuille européen d’identité numérique (EUDI Wallet)** | règlement (UE) 2024/1183 ; les États membres doivent proposer un portefeuille d’ici fin 2026 : où en est la France ? quel lien (ou absence de lien) avec la blockchain ? attestations électroniques d’attributs vs diplômes on-chain |
| 3 | **Pectra** (mise à jour Ethereum, mainnet mai 2025) | EIP-7702 (code délégué pour les comptes externes), EIP-7251 (solde effectif max des validateurs), augmentation du nombre de blobs : impact sur les portefeuilles et l’« abstraction de compte » |
| 4 | **Fusaka** (mise à jour Ethereum, mainnet 3 décembre 2025) | PeerDAS (EIP-7594), *Blob-Parameter-Only forks*, plafond de gas par transaction (EIP-7825), précompilé secp256r1 / P-256 (EIP-7951) : pourquoi c’est important pour les passkeys ? |
| 5 | **Glamsterdam** (prochaine mise à jour Ethereum) | **pas encore sur le mainnet** : testnets Sepolia et Hoodi en cours, mainnet visé début 2027 ; ePBS (EIP-7732), *block-level access lists* (EIP-7928), révision des coûts en gas |
| 6 | **Abstraction de compte** : ERC-4337, EIP-7702, comptes modulaires ERC-7579 | comment un utilisateur peut-il payer le gas en stablecoin ou se connecter avec une passkey ? |
| 7 | **Tokenisation d’actifs réels (RWA)** et jetons permissionnés (ERC-3643) | quels acteurs, quel cadre réglementaire (MiCA, régime pilote DLT) ? |
| 8 | **OWASP Smart Contract Top 10** (édition la plus récente) | évolutions par rapport à l’édition précédente ; lien avec le J3 |
| 9 | **Hyperledger Fabric 3.x et LF Decentralized Trust** | nouveautés (consensus BFT, versions 3.1.x), gouvernance du projet ; lien avec le J4 |
| 10 | **Stablecoins et euro numérique** | stablecoins sous MiCA (EMT/ART) ; état du projet d’euro numérique de la BCE |
| 11 | **Migration post-quantique des blockchains** | estimations de ressources pour casser secp256k1 (Google Quantum AI, mars 2026 ; IonQ, sept. 2026) ; Bitcoin BIP-360 / BIP-361 ; feuille de route post-quantique d’Ethereum (série PQAI de la Fondation Ethereum) ; Fabric et le BCCSP ; rôle de l’IA (correction d’erreurs, cryptanalyse). Support : [ressources/quantique.md](../ressources/quantique.md) |

## Grille d’évaluation (sur 20)

| Critère | Points | Attendu |
|---|---|---|
| Qualité et diversité des sources | 4 | ≥ 3 sources, ≥ 1 primaire, datées ; pas de source purement promotionnelle sans recoupement |
| Exactitude et statut des informations | 4 | dates et statuts justes ; distinction claire entre « annoncé », « en test » et « déployé » |
| Analyse d’impact | 4 | conséquences concrètes pour un développeur ou un architecte ; au moins un exemple |
| Esprit critique | 3 | limites, risques, controverses, points non tranchés |
| Restitution orale | 3 | 5 min tenues, clarté, réponses aux questions |
| Outil de veille mis en place | 2 | dispositif montré et réutilisable |

## Sources de départ

- Journal officiel de l’UE : <https://eur-lex.europa.eu>
- ESMA (MiCA) : <https://www.esma.europa.eu>
- AMF (PSAN / PSCA) : <https://www.amf-france.org>
- Commission européenne – EUDI Wallet : <https://ec.europa.eu/digital-building-blocks/sites/display/EUDIGITALIDENTITYWALLET>
- EIPs / ERCs : <https://eips.ethereum.org>
- Blog de la fondation Ethereum : <https://blog.ethereum.org>
- Feuille de route Ethereum : <https://ethereum.org/roadmap/>
- OWASP Smart Contract Top 10 : <https://owasp.org/www-project-smart-contract-top-10/>
- LF Decentralized Trust : <https://www.lfdecentralizedtrust.org>
