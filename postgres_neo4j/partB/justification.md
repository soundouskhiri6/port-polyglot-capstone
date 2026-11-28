## Justification du choix de Neo4j (brouillon à reformuler avec vos mots)

**Motif d'accès.** On part d'un conteneur et on suit de proche en proche les missions, les navires,
les ports et les autres conteneurs, avec une profondeur variable (« avec qui ce conteneur suspect
a-t-il été en contact, directement ou indirectement ? »).

**Pourquoi Neo4j.** Les relations sont stockées explicitement : chaque saut part des voisins du nœud
courant, sans recalculer une jointure sur toute la table. Cypher exprime un plus court chemin en
quelques lignes.

**Ce que l'on perdrait avec PostgreSQL seul.** Les mêmes questions restent possibles, mais demandent
des auto-jointures sur `conteneur_mission` ou un `WITH RECURSIVE`, plus longs à écrire, avec une
gestion manuelle des cycles, et souvent plus coûteux quand la profondeur augmente.

**Prix à payer.** Une seconde base à synchroniser par export CSV ; les données du graphe peuvent être
en retard. PostgreSQL reste la source de vérité.
