# Note de reproductibilité

Document destiné à un lecteur souhaitant **auditer** ou **rejouer** les
résultats du mémoire. Il complète le `README.md` en détaillant les garanties
offertes, leurs limites, et la procédure de vérification.

---

## 1. Trois niveaux de reproduction

| Niveau | Commande | Durée | Ce qui est vérifié |
|---|---|---|---|
| **A — Figures** | `plot_all_from_csv` | ~1 min | Les figures publiées découlent bien des CSV publiés |
| **B — Chaîne** | `run_all_tests` puis `main_run_all("fast_test")` | ~5 min | Le code s'exécute et les briques élémentaires sont correctes |
| **C — Campagne** | `main_run_all("publication")` puis `verify_results` | ~12 h | Les CSV publiés sont statistiquement reproductibles |

---

## 2. Niveau A — Vérifier que les figures découlent des données

```matlab
>> startup_otfs_project
>> check_environment
>> plot_all_from_csv
```

Le script se termine par un **tableau de contrôle** listant, pour chaque
scénario, les valeurs de BER à Eb/N₀ = 20 dB telles que lues dans les CSV,
avec le nombre d'erreurs observées. Ce tableau est à confronter au texte du
mémoire.

Points de contrôle à connaître :

- Le script **exige** les neuf fichiers CSV de la campagne de référence, dont
  les noms sont figés dans la constante `REF` en tête de `plot_all_from_csv.m`.
  Il ne prend jamais « le CSV le plus récent » — ce comportement, présent dans
  d'anciennes versions du projet, pouvait faire tracer une campagne différente
  de celle publiée.
- Aucune valeur numérique n'est écrite en dur dans le code de tracé. Les
  hauteurs de barres, les étiquettes et le plancher Monte Carlo sont tous
  calculés à partir des colonnes du CSV fourni.
- Un `BER = 0` est tracé au niveau du plancher et étiqueté `<plancher`, jamais
  avec une valeur numérique.

---

## 3. Niveau B — Vérifier la chaîne de traitement

```matlab
>> run_all_tests
```

Cinq tests unitaires :

| Test | Critère |
|---|---|
| Mapping QAM | Restitution exacte des bits pour M ∈ {4, 16, 64} ; puissance moyenne unitaire à 5 % |
| ISFFT / SFFT | `sfft2_otfs(isfft2_otfs(X)) == X` à 10⁻¹⁰ près |
| Préfixe cyclique | Restitution exacte du bloc en modes CP et RCP |
| Dimensions | Les trois chaînes produisent un vecteur de bits de taille correcte ; le couple modulateur/démodulateur OTFS est transparent en canal idéal |
| BER AWGN | Rapport BER simulé / BER théorique 4-QAM dans [0,5 ; 2,0] |

Puis, pour vérifier l'exécution de bout en bout :

```matlab
>> main_run_all("fast_test")
```

Le mode `fast_test` utilise 100 trames par point au lieu de 30 000. Il ne
reproduit **pas** les résultats publiés et ne doit pas être utilisé pour les
comparer.

---

## 4. Niveau C — Rejouer la campagne complète

```matlab
>> main_run_all("publication")
>> verify_results
```

### 4.1 Pourquoi une égalité stricte n'est pas attendue

Le générateur pseudo-aléatoire est initialisé **une seule fois** par campagne,
dans `config/default_params.m` :

```matlab
params.seed = 2026;
rng(params.seed, 'twister');
```

Il n'existe **pas** de graine par point de simulation. L'état du générateur au
moment de simuler un point donné dépend donc de tout ce qui a été tiré avant,
c'est-à-dire de l'ordre d'exécution complet de la campagne.

Conséquences :

1. Exécuter un scénario isolément ne redonne pas le CSV publié.
2. Deux campagnes complètes donnent des CSV proches mais non identiques.
3. Une même configuration nominale simulée dans plusieurs scénarios donne des
   valeurs différentes (voir §5).

### 4.2 Le critère de comparaison retenu

`verify_results.m` compare, point par point, les intervalles de confiance
binomiaux à 95 % :

> Deux estimations de BER sont déclarées **compatibles** si
> `[CI95_low_ref, CI95_high_ref]` et `[CI95_low_new, CI95_high_new]`
> se recouvrent.

C'est le critère statistiquement correct pour deux estimations Monte Carlo
indépendantes d'une même quantité. Un écart isolé aux très faibles BER
(comptage inférieur à la trentaine d'erreurs) reste possible ; un écart
systématique signale en revanche une divergence réelle du modèle ou des
paramètres.

### 4.3 Amélioration identifiée

Ajouter en tête de `core/simulate_ber_point.m` :

```matlab
rng(cfg.seed_base + 1000*scenario_idx + 10*point_idx, 'twister');
```

rendrait chaque point reproductible **indépendamment de l'ordre d'exécution**,
et permettrait une comparaison bit à bit. Cette modification n'a pas été
appliquée aux données publiées afin de ne pas invalider la campagne du mémoire ;
elle est retenue comme évolution pour les travaux ultérieurs.

---

## 5. Variabilité inter-scénarios documentée

Trois scénarios simulent la configuration nominale identique
(OTFS, 120 km/h, P = 9, 4-QAM, Eb/N₀ = 20 dB) avec des positions différentes
dans le flux du générateur :

| Scénario | BER | IC 95 % | Erreurs observées |
|---|---|---|---|
| S3 | 1,40×10⁻⁶ | [0,98 ; 1,82]×10⁻⁶ | 43 |
| S4 | 8,46×10⁻⁷ | [0,52 ; 1,17]×10⁻⁶ | 26 |
| S7 | 9,44×10⁻⁷ | [0,60 ; 1,29]×10⁻⁶ | 29 |

Les trois intervalles se recouvrent : l'écart est **statistiquement non
significatif**. Cette variabilité est documentée ici afin d'éviter toute
interprétation erronée lors d'une comparaison directe entre fichiers CSV issus
de scénarios différents.

---

## 6. Plancher de résolution Monte Carlo

Avec N_MC = 3×10⁴, N = 16, Msc = 32 et une modulation 4-QAM :

```
N_bits = N_MC × N × Msc × log2(M_Q) = 30 000 × 16 × 32 × 2 = 3,072×10⁷
```

Une valeur `BER = 0` signifie uniquement :

```
BER < 1 / N_bits = 3,26×10⁻⁸
```

Les points concernés sont exactement ceux avec `Nerrors = 0`. Ils apparaissent
en S1 (à partir de 12 dB), en S3 (OTFS à 30 km/h) et en S4 (P = 1, les trois
formes d'onde).

Pour les modulations d'ordre supérieur, le nombre de bits augmente et le
plancher descend : 6,14×10⁷ bits en 16-QAM, 9,22×10⁷ en 64-QAM.

---

## 7. Les deux horodatages de campagne

| Fichiers | Campagne | Motif |
|---|---|---|
| S1, S2 | `20260614_212717` | Non concernés par le correctif du 29 juin |
| S3 à S9 | `20260629_160548` | Campagne après correctif |

Le correctif du 29 juin 2026 portait exclusivement sur l'égalisation OFDM et
SC-FDE (`ofdm_chain.m`, `sc_fde_chain.m`) : l'égaliseur évalue désormais la
réponse du canal au centre de chaque symbole OFDM, ce qui rend la comparaison
symétrique avec OTFS (qui dispose d'une CSI parfaite Doppler-aware via la
matrice **H**) et supprime un plancher d'erreur non physique.

S1 (AWGN, OTFS seul) et S2 (référence EVA, OTFS seul) n'impliquent ni OFDM ni
SC-FDE. Ils ne sont donc pas affectés par ce correctif et n'ont pas été rejoués.
Réutiliser leurs CSV du 14 juin est méthodologiquement correct.

---

## 8. Ce que ce dépôt ne permet pas de vérifier

- **CSI parfaite** : aucune estimation de canal n'est simulée.
- **Aucun codage correcteur** : les BER sont non codés.
- **Coûts analytiques** : les valeurs de S9 sont des comptages d'opérations,
  issus de `complexity_energy_model.m` et `mp_complexity_model.m`, et non un
  profilage CPU. Elles ne doivent pas être présentées comme des mesures.
- **Aucune validation matérielle** : pas de plateforme SDR/USRP disponible au
  laboratoire.
- **Grille réduite** : NM = 512, contre plusieurs milliers dans une trame NR
  complète. Les tendances sont préservées, les valeurs absolues ne sont pas
  transposables.
