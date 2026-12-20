# TP1 – Atelier « Blockchain ou pas ? »

| | |
|---|---|
| **Durée** | 45 min (25 min en groupes + 20 min de restitution) |
| **Modalité** | groupes de 3 ou 4, un rapporteur par groupe |
| **Prérequis** | slides du Module 1 jusqu’à l’arbre de décision « Faut-il une blockchain ? » |
| **Compétence visée** | justifier un choix d’architecture (registre partagé ou non) devant un client |

## Objectifs

- Appliquer l’arbre de décision du cours à des besoins métier réalistes.
- Identifier les **acteurs**, leur **niveau de confiance mutuelle**, la **gouvernance** et les **contraintes** (performances, coûts, confidentialité, RGPD).
- Proposer une architecture alternative quand la blockchain n’est pas pertinente.

## Rappel : l’arbre de décision

1. Faut-il un état **partagé** entre plusieurs parties ?
2. Plusieurs parties **écrivent**-elles dans cet état ?
3. Ces parties se font-elles **mutuellement défiance** (ou ont-elles des intérêts divergents) ?
4. Un **tiers de confiance** acceptable par tous existe-t-il (ou peut-il être créé) ?
5. Les écritures doivent-elles être **vérifiables / auditables** par des tiers, sans qu’on puisse les réécrire en douce ?
6. Les participants sont-ils **connus** (→ permissionné) ou **ouverts à tous** (→ public) ?
7. Contraintes bloquantes ? Volume / latence, données personnelles à effacer, secret des affaires, coût par écriture.

Si la réponse à 1, 2 ou 3 est « non », ou à 4 « oui et il convient », une base de données (éventuellement un journal append-only signé) suffit en général.

## Les six cas

Pour chaque cas, le groupe remplit le tableau suivant :

| Critère | Réponse argumentée |
|---|---|
| Acteurs qui écrivent / qui lisent | |
| Confiance mutuelle ? Tiers de confiance possible ? | |
| Besoin d’auditabilité / de non-répudiation ? | |
| Contraintes (perfs, coûts, confidentialité, RGPD) | |
| **Verdict** : pas de blockchain / blockchain permissionnée / blockchain publique (ou L2) | |
| Architecture proposée en 2 lignes | |

### Cas 1 – Gestion des congés d’une PME

Une PME de 80 salariés veut « sécuriser » les demandes de congés : chaque salarié pose ses congés, le manager valide, les RH consultent. Le DSI a entendu dire que « la blockchain empêche la fraude ».

### Cas 2 – Traçabilité d’une filière agroalimentaire

Une coopérative laitière, trois transformateurs, deux transporteurs et une enseigne de distribution veulent partager les étapes de la vie d’un lot (collecte, analyses, températures, transformation, livraison) pour réagir vite en cas de rappel. Aucun acteur n’accepte que l’enseigne héberge seule la base ; chacun veut pouvoir prouver ce qu’il a déclaré, et certaines données (prix, volumes) ne doivent pas être visibles des concurrents.

### Cas 3 – Diplômes vérifiables d’une école

Une école veut permettre à n’importe quel recruteur, partout dans le monde, de vérifier qu’un diplôme est authentique, même si l’école ferme un jour. Les diplômes contiennent nom, prénom, date de naissance et mention.

### Cas 4 – Dossier patient partagé entre hôpitaux

Un groupement de cinq hôpitaux veut une « blockchain santé » pour stocker les dossiers médicaux de ses patients afin qu’ils soient partagés et infalsifiables.

### Cas 5 – Billetterie d’un festival avec revente encadrée

Un festival veut émettre ses billets de façon à ce que les spectateurs puissent les revendre entre eux sans passer par le festival, tout en plafonnant le prix de revente et en reversant une commission à l’organisateur. Le festival veut que la règle soit visible et ne puisse pas être modifiée arbitrairement par une plateforme de revente.

### Cas 6 – Journal d’audit interne d’une banque

La direction de la conformité d’une banque veut garantir que les journaux d’accès à son système de paiement ne puissent pas être modifiés a posteriori, y compris par un administrateur interne, et pouvoir le prouver au régulateur.

## Étapes

1. (2 min) Le formateur attribue deux cas par groupe (chaque cas traité par au moins deux groupes).
2. (20 min) Le groupe remplit le tableau pour ses deux cas en suivant l’arbre de décision.
3. (3 min) Le groupe prépare une phrase-verdict par cas, compréhensible par un décideur non technique.
4. (20 min) Restitution : chaque rapporteur présente un cas ; les autres groupes ayant traité le même cas réagissent ; le formateur complète avec le corrigé.

## Critères de réussite

- Chaque verdict s’appuie sur au moins **trois** critères de l’arbre de décision.
- Le groupe propose une **alternative concrète** lorsqu’il rejette la blockchain.
- Les données personnelles ne sont **jamais** inscrites en clair sur un registre immuable.

## Pour aller plus loin

- Pour le cas 2, esquisser quelles organisations porteraient les nœuds d’endossement dans une solution Hyperledger Fabric (on y reviendra au J4).
- Pour le cas 3, comparer une solution blockchain et une solution « attestation électronique » au sens d’eIDAS 2 (lien avec la veille).

Corrigé : [../solution/TP1-corrige.md](../solution/TP1-corrige.md)
