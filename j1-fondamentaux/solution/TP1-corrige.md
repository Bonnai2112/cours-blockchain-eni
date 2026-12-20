# Corrigé TP1 – « Blockchain ou pas ? »

> Il n’y a pas toujours une seule bonne réponse : on évalue la **qualité de l’argumentation**. Les verdicts ci-dessous sont ceux que le formateur défend ; un verdict différent bien argumenté est accepté.

## Synthèse

| Cas | Verdict | Critère décisif |
|---|---|---|
| 1 – Congés PME | **Pas de blockchain** | un seul acteur, tiers de confiance naturel (l’employeur) |
| 2 – Filière agroalimentaire | **Blockchain permissionnée** (type Fabric) | plusieurs écrivains en défiance, pas de tiers accepté, besoin de confidentialité entre concurrents |
| 3 – Diplômes vérifiables | **Ancrage d’empreintes sur une blockchain publique** (ou attestations eIDAS 2) — jamais de données personnelles on-chain | vérification par n’importe qui, pérennité au-delà de l’école |
| 4 – Dossier patient | **Pas de blockchain pour les données** ; éventuellement un registre permissionné de journaux d’accès / consentements | données de santé (RGPD art. 9, hébergement HDS), droit à l’effacement, confidentialité |
| 5 – Billetterie | **Blockchain publique** (souvent une couche 2) avec jetons NFT et règles codées dans le contrat | revente pair-à-pair sans intermédiaire, règles transparentes et non modifiables unilatéralement |
| 6 – Journal d’audit bancaire | **Pas de blockchain** : journal append-only chaîné et signé, horodatage qualifié, stockage WORM | un seul acteur ; le besoin est l’inaltérabilité prouvable, pas la décentralisation |

## Détail par cas

### Cas 1 – Congés d’une PME → pas de blockchain

- **État partagé ?** Oui, mais au sein d’une seule organisation.
- **Plusieurs écrivains en défiance ?** Non : salariés, managers et RH relèvent du même employeur, qui est le tiers de confiance légitime (et juridiquement responsable).
- **Ce que la blockchain apporterait** : rien que n’apportent déjà un SIRH, une authentification forte et un journal d’audit. Elle ajouterait coût, complexité et un problème RGPD (données RH inscrites de manière permanente).
- **Alternative** : SIRH du marché ou application interne + base relationnelle + traçabilité (qui a validé quoi, quand).
- **Message au décideur** : « la fraude se combat par les droits d’accès et l’audit, pas par un registre distribué ».

### Cas 2 – Traçabilité laitière → blockchain permissionnée

- **Plusieurs écrivains** (coopérative, transformateurs, transporteurs, enseigne) avec des **intérêts divergents** (litiges sur la chaîne du froid, responsabilité en cas de rappel).
- **Pas de tiers accepté** : l’énoncé dit explicitement que personne ne veut que l’enseigne héberge seule la base. Un tiers neutre (interprofession) serait une alternative à étudier.
- **Non-répudiation** : chaque acteur signe ce qu’il déclare.
- **Confidentialité** : prix et volumes ne doivent pas être visibles des concurrents → un réseau **public** est inadapté ; un réseau **permissionné** avec canaux / collections de données privées (Hyperledger Fabric) répond au besoin. Les participants sont connus (identités X.509).
- **Limites à signaler** : « garbage in, garbage out » (la blockchain ne garantit pas que la température saisie est vraie → capteurs, audits) ; gouvernance du consortium à formaliser (qui admet un nouveau membre, qui paie les nœuds).
- **Lien J4** : c’est typiquement le cas d’usage étudié avec Fabric (politique d’endossement multi-organisations).

### Cas 3 – Diplômes vérifiables → empreintes sur blockchain publique, données hors chaîne

- **Lecteurs ouverts à tous** (recruteurs du monde entier) et **pérennité** au-delà de l’existence de l’école → une blockchain publique est le seul registre qui ne dépend pas de l’émetteur.
- **Un seul écrivain** (l’école) : la décentralisation de l’écriture n’est pas nécessaire, c’est la **vérifiabilité indépendante** qui justifie le choix.
- **RGPD** : le diplôme contient des données personnelles → **jamais** en clair on-chain. On inscrit l’**empreinte** (hash) du document, éventuellement salée, et l’adresse de l’émetteur ; le diplôme reste chez le titulaire (PDF signé). Révocation possible par un drapeau (cf. `DocumentRegistry` du TP4).
- **Alternative sérieuse** : attestations électroniques d’attributs dans le portefeuille européen d’identité numérique (eIDAS 2), signées par l’école ; ne nécessite pas de blockchain mais dépend de l’infrastructure de confiance européenne. Bon sujet de veille.
- **Point d’attention** : la clé privée de l’école devient critique (multisig, HSM → fil rouge `MultiSigWallet`).

### Cas 4 – Dossier patient → pas de blockchain pour les données médicales

- Données de **santé** (catégorie particulière, RGPD art. 9) : hébergement certifié HDS obligatoire en France, droit de rectification et d’effacement, secret médical. L’immutabilité et la réplication chez tous les participants sont **contraires** à ces exigences.
- « Infalsifiable » est atteignable avec signatures, contrôle d’accès et journaux d’audit.
- Les cinq hôpitaux appartiennent à un groupement : un **tiers de confiance** existe (structure du groupement, éventuellement un hébergeur HDS commun), et des standards d’échange existent (HL7 FHIR, DMP / Mon espace santé).
- **Usage possible et limité** : registre permissionné des **consentements** ou des **journaux d’accès** (qui a consulté quel dossier), sans données médicales, seulement des pointeurs et empreintes.
- **Message au décideur** : « la blockchain n’est pas un coffre-fort à données : tout ce qu’on y écrit est copié chez tous et ne s’efface pas ».

### Cas 5 – Billetterie avec revente encadrée → blockchain publique

- **Écrivains multiples et non connus à l’avance** (les spectateurs qui revendent), sans intermédiaire souhaité → réseau public.
- **Règles transparentes et non modifiables unilatéralement** : plafond de prix et commission codés dans le contrat (standard ERC-721 + royalties ERC-2981 à titre informatif, contrôle du prix lors du transfert).
- **Limites** : coût et latence → couche 2 recommandée ; expérience utilisateur (portefeuille, gas) → abstraction de compte (ERC-4337 / EIP-7702) ; contournement possible du plafond par paiement hors chaîne ; contrôle à l’entrée (signature d’un défi par le portefeuille, QR dynamique) ; données nominatives hors chaîne.
- **Alternative** : plateforme de revente officielle centralisée (solution majoritaire aujourd’hui), plus simple, mais le festival reste l’intermédiaire obligatoire.

### Cas 6 – Journal d’audit d’une banque → pas de blockchain

- **Un seul acteur** (la banque) ; le régulateur lit mais n’écrit pas.
- Le besoin est l’**inaltérabilité prouvable**, y compris vis-à-vis d’un administrateur : un **journal append-only chaîné par hachage** (chaque entrée inclut le hash de la précédente), **signé**, avec **horodatage qualifié** périodique par un tiers (eIDAS) et stockage WORM couvre ce besoin.
- On peut aussi **ancrer** périodiquement la racine de Merkle du journal sur une blockchain publique : faible coût, preuve indépendante, aucune donnée exposée. C’est une option, pas une nécessité.
- **Message au décideur** : « on prend à la blockchain ses briques cryptographiques (hash chaîné, signatures), pas son consensus ».

## Pièges fréquents à relever pendant la restitution

- Confondre **immutabilité** et **vérité** : la blockchain garantit qu’une donnée n’a pas changé, pas qu’elle était juste.
- Oublier la **gouvernance** (qui exploite les nœuds, qui paie, qui décide des mises à jour).
- Mettre des **données personnelles** on-chain « parce que c’est chiffré » : le chiffrement d’aujourd’hui peut être cassé demain et la donnée chiffrée reste une donnée personnelle.
- Penser que « privé » = « confidentiel » : dans un réseau permissionné, tous les membres d’un canal voient les données de ce canal.
