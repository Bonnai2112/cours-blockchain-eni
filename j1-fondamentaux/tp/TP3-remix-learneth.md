# TP3 – Remix IDE + LearnEth : parcours guidé Solidity

| | |
|---|---|
| **Durée** | 60 min |
| **Modalité** | individuel (entraide en binôme encouragée) |
| **Prérequis** | slides « Solidity : les bases » ; navigateur ; compte GitHub conseillé |
| **Outils** | <https://remix.ethereum.org> + plugin **LearnEth** |

## Objectifs

- Prendre en main Remix : éditeur, compilateur, déploiement sur la **Remix VM**, interaction avec un contrat, terminal.
- Pratiquer les notions du cours à travers une sélection d’étapes du tutoriel **« Solidity Beginner Course »** de LearnEth : types, fonctions `view` / `pure`, modifiers et constructeur, visibilité, mappings, *data locations*, gas.

> LearnEth est un plugin officiel de Remix ; ses tutoriels sont maintenus par la communauté Remix (dépôt `remix-project-org/remix-workshops`). On s’en sert tel quel : ce document indique **quelles étapes faire** et **ce qu’il faut en retenir**, il ne reproduit pas le contenu.

## Mise en place (5 min)

1. Ouvrir <https://remix.ethereum.org>.
2. Cliquer sur l’icône **Plugin Manager** (prise électrique, en bas de la barre latérale gauche), chercher **LEARNETH** et cliquer sur *Activate*.
3. Ouvrir LearnEth (icône « chapeau de diplômé ») : la liste des tutoriels se charge depuis GitHub.
4. Si le chargement échoue (limite de requêtes GitHub en salle) : créer un jeton GitHub (*Settings → Developer settings → Personal access tokens*, aucun droit particulier nécessaire) et le coller dans **Remix → Settings → GitHub credentials**, puis recharger LearnEth.
5. Pour les plus à l’aise avec Remix, passer directement à l’étape 7. Sinon, faire rapidement les étapes *Loading & Compiling*, *Deploying to the Remix VM* et *Interacting with Functions* du tutoriel **« Basics of Remix »**.

## Fonctionnement d’une étape LearnEth

Chaque étape ouvre un fichier `.sol` dans l’éditeur et propose un exercice (*Assignment*). Le bouton **Check Answer** compile votre fichier et lance des tests unitaires Remix ; **Show answer** affiche la solution (à n’utiliser qu’après avoir essayé !). **Next** passe à l’étape suivante.

## Parcours (55 min)

Ouvrir le tutoriel **« Solidity Beginner Course »**. Faire les étapes dans l’ordre ; les étapes marquées ★ sont **obligatoires**, les autres sont à faire si le temps le permet ou à reprendre le soir.

| # | Étape LearnEth (nom exact) | ★ | Durée indicative | Ce qu’il faut en retenir |
|---|---|---|---|---|
| 1 | **1. Introduction** | ★ | 5 min | cycle compiler → déployer sur Remix VM → appeler une fonction ; où lire le résultat dans le terminal |
| 2 | **2. Basic Syntax** | | 3 min | licence SPDX, `pragma`, déclaration de contrat |
| 3 | **3. Primitive Data Types** | ★ | 6 min | `bool`, `uint8…uint256`, `int`, `address`, `bytes32` ; valeurs par défaut ; bornes `type(uint8).max` |
| 4 | **4. Variables** | | 4 min | variables d’état / locales / globales (`msg.sender`, `block.timestamp`, `block.number`) |
| 5 | **5.1 Functions - Reading and Writing to a State Variable** | | 4 min | écrire l’état = transaction (coûte du gas) ; lire = appel gratuit |
| 6 | **5.2 Functions - View and Pure** | ★ | 5 min | `view` lit l’état sans le modifier ; `pure` ne le lit même pas |
| 7 | **5.3 Functions - Modifiers and Constructors** | ★ | 8 min | `modifier` + `_;` ; constructeur exécuté une seule fois au déploiement ; prépare le `onlyOwner` du TP4 |
| 8 | **6. Visibility** | ★ | 6 min | `public` / `external` / `internal` / `private` ; « privé » ne veut pas dire « secret » |
| 9 | **8.2 Data Structures - Mappings** | | 5 min | `mapping(address => uint)` : pas d’itération, valeur par défaut pour toute clé |
| 10 | **9. Data Locations** | ★ | 8 min | `storage` (persistant), `memory` (temporaire, copie), `calldata` (lecture seule) ; référence vs copie |
| 11 | **10.2 Transactions - Gas and Gas Price** | ★ | 6 min | lire le coût en gas d’un déploiement dans le terminal Remix ; *gas limit* vs *gas price* |

Étapes non retenues aujourd’hui (bonus du soir) : *5.4 Functions - Inputs and Outputs*, *7.1 / 7.2 Control Flow*, *8.1 Arrays*, *8.3 Structs*, *8.4 Enums*, *10.1 Ether and Wei*, *10.3 Sending Ether* (cette dernière sera reprise avec la sécurité au J3).

## Consignes de travail

- Toujours **essayer** avant *Show answer* ; noter les erreurs du compilateur rencontrées.
- Pour chaque étape ★, observer dans le terminal Remix la transaction générée (déploiement ou appel) et son coût en gas.
- Étape 9. Data Locations : modifier une variable `memory` puis une référence `storage`, redéployer et constater la différence sur l’état.
- Étape 10.2 : comparer le gas de deux déploiements (avec et sans une variable d’état supplémentaire).

## Critères de réussite

- Les 7 étapes ★ affichent le message de réussite de *Check Answer*.
- L’apprenant sait expliquer, avec ses mots, la différence entre `storage`, `memory` et `calldata` et entre `view` et `pure`.
- L’apprenant sait retrouver le coût en gas d’une transaction dans le terminal Remix.

## Pour aller plus loin

- Tutoriel LearnEth **« Solidity Beginner Course »** : finir les étapes bonus.
- Remix : ouvrir l’onglet **Debugger** sur une transaction et avancer pas à pas dans les opcodes (tutoriel LearnEth *« Opcodes in the Debugger »*).
- Lire la section *Cheatsheet* de la documentation Solidity.

Corrigé et points d’attention : [../solution/TP3-corrige.md](../solution/TP3-corrige.md)
