# Fiche formateur : menace quantique, IA et pistes post-quantiques

> État des lieux de décembre 2026. Ce domaine évolue vite : revérifiez les chiffres et les statuts avant chaque session.
> Utilisée au J1 (10h00 – 10h25, slides « Menace quantique ») et comme point de départ du sujet de veille n° 11.

## 1. Ce que le quantique casse, et ce qu’il ne casse pas

| Primitive | Utilisée par | Algorithme quantique | Effet |
|---|---|---|---|
| ECDSA secp256k1 | Comptes Bitcoin (anciens formats) et Ethereum | Shor | **Cassé** : la clé privée se déduit de la clé publique |
| Schnorr secp256k1 (BIP-340) | Bitcoin Taproot | Shor | **Cassé** : même courbe, même problème du logarithme discret |
| BLS12-381 | Signatures des validateurs Ethereum | Shor | **Cassé** |
| Engagements KZG | Blobs Ethereum (EIP-4844) | Shor | **Cassé** (le couplage repose sur les courbes) |
| ECDSA P-256 / X.509 | Identités Hyperledger Fabric | Shor | **Cassé** |
| Keccak-256, SHA-256 | Adresses, Merkle, minage | Grover | Gain seulement quadratique : il reste environ 128 bits de sécurité, ce qui suffit |

**Schnorr n’apporte aucune protection supplémentaire face au quantique.** Ses avantages (agrégation, linéarité) n’ont rien à voir avec la résistance à Shor.

## 2. Les estimations de ressources en 2026

| Source | Ressources | Durée | Hypothèses |
|---|---|---|---|
| Google Quantum AI, livre blanc de mars 2026 ([arXiv 2603.28846](https://arxiv.org/abs/2603.28846)) | ≈ 1 200 qubits logiques (version économe en espace) à ≈ 1 450 (version rapide), moins de 500 000 qubits physiques | 18 à 23 min, 9 à 12 min avec précalcul | Supraconducteurs, taux d’erreur physique de 10⁻³ |
| IonQ, septembre 2026 ([communiqué](https://www.ionq.com/news/ionq-publishes-worlds-first-fully-compiled-end-to-end-blueprint-for-breaking-256-bit-elliptic-curve-signatures)) | ≈ 20 000 ions piégés | ≈ 26 jours par essai | Codes qLDPC, taux d’erreur à deux qubits de 10⁻⁴ |

Aucune machine de cette taille n’existe aujourd’hui. Pour un projet d’entreprise, le repère le plus concret vient du NIST : son projet **NIST IR 8547** prévoit de déprécier ECDSA et RSA en 2030, puis de les interdire en 2035.

### Deux types d’attaque

- **Au repos.** La clé publique est déjà publiée, ce qui laisse des jours ou des semaines pour calculer la clé privée. Ce sont les fonds dormants qui sont visés en premier.
- **À la dépense.** La clé publique apparaît dans une transaction en attente. Si le calcul tient dans le délai d’un bloc, l’attaquant publie une transaction concurrente. Les estimations de Google, de 9 à 12 minutes avec précalcul, se rapprochent du temps de bloc de Bitcoin.

## 3. Qui est exposé

- **Bitcoin.** Les sorties P2PK et Taproot (P2TR, `bc1p`) contiennent la clé publique. Les adresses hachées (P2PKH, P2WPKH) ne la révèlent qu’au moment de la dépense, et toute adresse réutilisée reste exposée. Selon BIP-361, 6,5 à 6,9 millions de BTC étaient exposés au 1er mars 2026.
- **Ethereum.** Tout compte externe qui a déjà envoyé une transaction est exposé, car la clé publique se déduit de la signature (`ecrecover`). S’y ajoutent les validateurs (BLS), les blobs (KZG) et les SNARK à couplage.
- **Hyperledger Fabric.** Les certificats X.509 ECDSA P-256 des peers, des orderers, des clients et des CA sont exposés.

## 4. Le rôle de l’IA

- **Accélérer le matériel quantique.** La correction d’erreurs est le principal obstacle. Des décodeurs neuronaux comme AlphaQubit (Google DeepMind, *Nature*, 2024) font mieux que les décodeurs classiques.
- **Améliorer les algorithmes.** Dans sa série **PQAI** (« post-quantique et post-IA », PQAI #0 le 23 novembre 2026, PQAI #1 le 24 novembre 2026), la Fondation Ethereum précise que les progrès de l’IA n’impliquent pas directement que les hypothèses de difficulté tomberont. Elle juge pourtant prudent de s’appuyer dès maintenant sur les hypothèses les plus faibles possibles, celles des fonctions de hachage.
- **Trouver des failles d’implémentation.** C’est le risque le plus immédiat : canaux auxiliaires, mauvais aléa, vérifications manquantes. Le sujet est repris au J3.

## 5. Les pistes des communautés

### Standards du NIST, publiés en août 2024

- **FIPS 203 ML-KEM** : échange de clés fondé sur les réseaux euclidiens.
- **FIPS 204 ML-DSA** : signature fondée sur les réseaux euclidiens.
- **FIPS 205 SLH-DSA** : signature fondée sur les fonctions de hachage, sans état.

### Bitcoin

- **BIP-360, Pay-to-Merkle-Root (P2MR, adresses `bc1z`).** Proposée à l’origine sous le nom de P2QRH, elle a été fusionnée en brouillon le 11 février 2026. Elle supprime la dépense par clé de Taproot pour ne plus exposer de clé publique. Elle n’ajoute pas encore de signature post-quantique : ce sera l’objet d’un futur BIP.
- **BIP-361, « Post Quantum Migration and Legacy Signature Sunset ».** Publiée en avril 2026, elle prévoit une migration, puis le gel des anciens types de signature. La proposition est controversée, car les fonds non migrés resteraient bloqués.
- **Aucun schéma de signature post-quantique n’a encore été choisi.** Le débat reste ouvert sur le sort des fonds dormants : les brûler, les geler ou permettre une récupération différée.

### Ethereum

- Une équipe post-quantique existe à la Fondation depuis janvier 2026 (voir [pq.ethereum.org](https://pq.ethereum.org/)).
- **Validateurs.** Les signatures BLS seraient remplacées par des signatures fondées sur le hachage (leanXMSS). Comme celles-ci font environ 3 000 octets contre 96 pour BLS, elles seraient agrégées par SNARK (leanVM).
- **Comptes.** L’abstraction de compte (**EIP-8141**, envisagée pour Hegotá) apporterait l’« agilité de signature » : chaque utilisateur pourrait passer à une signature post-quantique.
- **Blobs.** Les engagements KZG seraient remplacés par des engagements fondés sur le hachage ou sur les réseaux euclidiens (sujet encore en recherche).
- **PQAI #1** recommande Keccak-256 comme fonction de hachage. La cible interne est fin 2029, avec une revue du calendrier en janvier 2027. Les noms et le contenu des mises à jour peuvent encore changer.

### Hyperledger Fabric

- La cryptographie passe par un fournisseur modulaire, le BCCSP. Les identités sont des certificats X.509 gérés par les CA et les MSP.
- Il existe des prototypes académiques, comme PQFabric ([arXiv 2010.06571](https://arxiv.org/abs/2010.06571)).
- **Nous n’avons pas trouvé de feuille de route post-quantique officielle publiée.** Ce point est à vérifier en veille.

## 6. Recommandations pour les développeurs

1. **Concevoir crypto-agile.** Évitez de figer `ecrecover` dans la logique métier. Passez par une interface de vérification remplaçable, comme ERC-1271 ou l’abstraction de compte.
2. **Limiter l’exposition.** Ne réutilisez pas les adresses, ne publiez pas de clés publiques sans nécessité, et prévoyez la rotation des clés et des certificats.
3. **Prévoir la migration.** Un contrat immuable ne changera pas d’algorithme tout seul. Prévoyez dès la conception un chemin de migration des fonds et des droits (voir J3 : proxies et upgradabilité).
4. **Suivre la veille.** C’est l’objet du sujet de veille n° 11.

## Sources (consultées en décembre 2026)

- Google Quantum AI, *Securing Elliptic Curve Cryptocurrencies against Quantum Vulnerabilities* : <https://arxiv.org/abs/2603.28846>
- IonQ, *Computing 256-bit elliptic curve discrete logarithms in 26 days* : <https://www.ionq.com/news/ionq-publishes-worlds-first-fully-compiled-end-to-end-blueprint-for-breaking-256-bit-elliptic-curve-signatures>
- Analyse de l’estimation IonQ : <https://postquantum.com/post-quantum/ionq-secp256k1-resource-estimate/>
- ethereum.org, *Post-quantum cryptography on Ethereum* : <https://ethereum.org/roadmap/security/quantum-resistance/>
- The Quantum Insider, *Ethereum Plans Shift to Hash-Based Signatures* (27 novembre 2026) : <https://thequantuminsider.com/2026/11/27/ethereum-shift-hash-based-signatures-post-quantum-security/>
- PQAI #0, *Preparing Ethereum for a Post-Quantum, Post-AI World* (traduction) : <https://www.aicoin.com/en/article/559361>
- BIP-360 (P2MR) : <https://www.spark.money/research/bitcoin-bip-360-quantum-resistant-address-format>
- BIP-360 et BIP-361, rapport de l’OICV (IOSCO) : <https://www.tftc.io/iosco-quantum-risk-report-bitcoin-bip-360-post-quantum>
- Dépôt des BIPs : <https://github.com/bitcoin/bips>
- Google DeepMind, AlphaQubit : <https://blog.google/technology/google-deepmind/alphaqubit-quantum-error-correction/>
- PQFabric : <https://arxiv.org/abs/2010.06571>
