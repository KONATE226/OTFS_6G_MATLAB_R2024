# OTFS_6G_MATLAB_R2024

Simulateur Monte Carlo d'une chaîne **MC-OTFS** (*Multi-Carrier Orthogonal Time
Frequency Space*) comparée à l'**OFDM** et au **SC-FDE** en canal **EVA 3GPP**,
pour des vitesses de 30 à 27 000 km/h.

Ce dépôt contient l'intégralité du code, des paramètres et des données brutes
permettant de reproduire toutes les figures et tous les chiffres du mémoire de
Master associé, sans aucune donnée externe.

---

## Table des matières

1. [Contexte académique](#1-contexte-académique)
2. [Démarrage rapide](#2-démarrage-rapide-5-minutes)
3. [Prérequis](#3-prérequis)
4. [Arborescence du dépôt](#4-arborescence-du-dépôt)
5. [Rôle de chaque module](#5-rôle-de-chaque-module)
6. [Les neuf scénarios](#6-les-neuf-scénarios)
7. [Format des fichiers de résultats](#7-format-des-fichiers-de-résultats)
8. [Procédures d'exécution](#8-procédures-dexécution)
9. [Correspondance figures ↔ code ↔ données](#9-correspondance-figures--code--données)
10. [Résultats de référence](#10-résultats-de-référence)
11. [Reproductibilité : ce qui est garanti et ce qui ne l'est pas](#11-reproductibilité--ce-qui-est-garanti-et-ce-qui-ne-lest-pas)
12. [Choix de modélisation à connaître avant de lire les résultats](#12-choix-de-modélisation-à-connaître-avant-de-lire-les-résultats)
13. [Limites du périmètre](#13-limites-du-périmètre)
14. [Licence et citation](#14-licence-et-citation)

---

## 1. Contexte académique

| | |
|---|---|
| **Auteur** | KONATE Abdoul Kayoum |
| **Mémoire** | *Évaluation des performances de la modulation OTFS pour les communications 6G à forte mobilité* (Thème 38) |
| **Diplôme** | Master en Informatique, option Réseaux Émergents, IoT et Intelligence Embarquée (RIoT/IE) |
| **Établissement** | UFR-SEA, Université Joseph KI-ZERBO (UJKZ), Ouagadougou, Burkina Faso |
| **Laboratoire** | LAMI |
| **Directeur de mémoire** | Dr KOURAOGO Pegdwindé Justin |
| **Collaborateur scientifique** | Dr GUEL Désiré |
| **Année académique** | 2025–2026 |

---

## 2. Démarrage rapide (5 minutes)

Ces trois commandes suffisent pour reproduire **toutes les figures du mémoire**
à partir des données déjà présentes dans le dépôt. Aucune simulation n'est
relancée : le temps d'exécution est de l'ordre de la minute.

```matlab
>> startup_otfs_project      % ajoute config/ core/ scenarios/ plots/ tests/ au path
>> check_environment          % vérifie MATLAB, toolboxes, arborescence, données
>> plot_all_from_csv          % régénère les 15 figures dans results/figures/
```

Pour vérifier au passage que la chaîne de traitement fonctionne :

```matlab
>> run_all_tests              % 5 tests unitaires, ~30 secondes
```

> **Aucun chemin absolu n'est utilisé nulle part.** Tous les chemins sont
> calculés relativement à l'emplacement des fichiers `.m`. Le dépôt fonctionne
> tel quel, sous Windows, Linux ou macOS, quel que soit le dossier de clonage.

---

## 3. Prérequis

| Élément | Version de référence | Statut |
|---|---|---|
| MATLAB | **R2024a** (24.1) | obligatoire |
| Communications Toolbox | 24.1 | obligatoire (`qammod`, `qamdemod`) |
| Signal Processing Toolbox | 24.1 | obligatoire (FFT/IFFT, filtrage) |
| Statistics and Machine Learning Toolbox | 24.1 | recommandé |
| Parallel Computing Toolbox | 24.1 | facultatif |

`check_environment` contrôle tout cela et affiche un rapport détaillé.

**Configuration matérielle de la campagne publiée :** Intel Core i9-14900K
(24 cœurs), 16 Go DDR5, Windows 11 Pro 64 bits. Temps de calcul cumulé des scénarios : **≈ 12 h** en mode `publication`.

---

## 4. Arborescence du dépôt

```
OTFS_6G_MATLAB_R2024/
│
├── README.md                       ← ce fichier
├── LICENSE                         ← licence MIT
├── CITATION.cff                    ← métadonnées de citation
├── .gitignore
│
├── startup_otfs_project.m          ← ajoute les dossiers au path MATLAB
├── check_environment.m             ← contrôle MATLAB, toolboxes, données
├── main_run_all.m                  ← ORCHESTRATEUR : exécute S1 → S9
├── plot_all_from_csv.m             ← régénère TOUTES les figures depuis les CSV
├── verify_results.m                ← compare une nouvelle campagne à la référence et est utilisé 
│         après une nouvelle campagne et nécessite le chemin du dossier contenant les nouveaux CSV.
│
├── config/
│   ├── default_params.m            ← TOUS les paramètres (N, Msc, Δf, fc, N_MC, graine)
│   ├── validate_params.m           ← contrôle de cohérence et champs dérivés
│   └── scenario_table.m            ← table récapitulative des scénarios
│
├── core/                           ← bibliothèque de traitement du signal
│   ├── eva_profile.m               ← profil EVA 3GPP TS 36.104 (9 trajets)
│   ├── generate_dd_channel.m       ← tirage retards / gains / Doppler
│   ├── build_dd_channel_matrix.m   ← matrice canal creuse délai-Doppler
│   ├── apply_doubly_dispersive_channel.m ← canal temporel (OFDM/SC)
│   ├── isfft2_otfs.m               ← ISFFT séparable
│   ├── sfft2_otfs.m                ← SFFT séparable (inverse exacte)
│   ├── otfs_modulate.m             ← grille DD → signal temporel + CP
│   ├── otfs_demodulate.m           ← signal temporel → grille DD
│   ├── add_cp.m / remove_cp.m      ← préfixe cyclique CP et RCP
│   ├── qam_mod_bits.m / qam_demod_bits.m ← mapping QAM (UnitAveragePower)
│   ├── add_awgn_ebn0.m             ← bruit AWGN calibré en Eb/N0
│   ├── lmmse_detector.m            ← détecteur LMMSE — utilisé dans S1 à S8
│   ├── mp_detector.m               ← détecteur Message Passing (non utilisé, cf. §12)
│   ├── ofdm_chain.m                ← chaîne OFDM de référence + égalisation
│   ├── sc_fde_chain.m              ← chaîne SC-FDE de référence
│   ├── simulate_ber_point.m        ← boucle Monte Carlo d'un point (Eb/N0)
│   ├── complexity_energy_model.m   ← modèle analytique coût / énergie (S9)
│   ├── mp_complexity_model.m       ← coût analytique du détecteur MP
│   ├── spectral_efficiency_cp_rcp.m← efficacité spectrale CP vs RCP
│   ├── theoretical_qpsk_ber.m      ← BER théorique 4-QAM (validation S1)
│   └── save_scenario_result.m      ← écriture CSV + MAT horodatés
│
├── scenarios/                      ← 9 scripts, un par scénario
│   ├── run_S1_awgn_validation.m
│   ├── run_S2_eva_reference_120kmh.m
│   ├── run_S3_waveform_speed_comparison.m
│   ├── run_S4_path_count_impact.m
│   ├── run_S5_delay_spread_impact.m
│   ├── run_S6_extreme_doppler_leo.m
│   ├── run_S7_qam_order_impact.m
│   ├── run_S8_cp_vs_rcp_otfs.m
│   └── run_S9_complexity_energy.m
│
├── plots/
│   ├── plot_ber_curves.m           ← courbes BER (échelle commune, plancher MC)
│   ├── plot_ber_histograms.m       ← histogrammes comparatifs à Eb/N0 fixé
│   ├── plot_S9_complexity_energy.m ← figure coût / énergie
│   ├── plot_complexity_energy.m    ← variante utilisée pendant les campagnes
│   └── plot_spectral_efficiency.m  ← efficacité spectrale CP / RCP
│
├── tests/
│   └── run_all_tests.m             ← 5 tests unitaires
│
├── results/
│   ├── csv/                        ← 9 fichiers de DONNÉES BRUTES publiées
│   └── figures/                    ← figures PNG 300 dpi + sources .fig
│
└── docs/
    └── reproducibility.md          ← note de reproductibilité détaillée
```

---

## 5. Rôle de chaque module

### 5.1 Point d'entrée et orchestration

| Fichier | Rôle | Sortie |
|---|---|---|
| `startup_otfs_project.m` | Ajoute `config/`, `core/`, `scenarios/`, `plots/`, `tests/` au path MATLAB. **À lancer en premier.** | — |
| `check_environment.m` | Vérifie MATLAB, toolboxes, arborescence, fonctions sur le path, présence et taille des 9 CSV. | rapport console |
| `main_run_all.m` | Exécute S1 → S9 en séquence, agrège les tables, écrit un CSV global. | `results/csv/*.csv`, `results/figures/*` |
| `plot_all_from_csv.m` | Régénère **toutes** les figures du mémoire depuis les CSV, sans simuler. Imprime un tableau de contrôle des valeurs. | 15 figures |
| `verify_results.m` | Compare les CSV d'une nouvelle campagne à ceux de la campagne publiée, par recouvrement des IC à 95 %. | rapport console |

### 5.2 Configuration (`config/`)

| Fichier | Rôle | Paramètres clés |
|---|---|---|
| `default_params.m` | Point d'entrée **unique** de tous les paramètres numériques. Deux modes : `"fast_test"` (100 trames) et `"publication"` (30 000 trames). | `N=16`, `Msc=32`, `deltaF=15e3`, `fc=4e9`, `EbN0dB=0:2:20`, `seed=2026` |
| `validate_params.m` | Vérifie la cohérence, calcule les champs dérivés (`lCP`, `numBitsPerFrame`, `B`, `Tf`), émet un avertissement pour le cas LEO. | — |
| `scenario_table.m` | Table récapitulative des scénarios, à usage documentaire. | — |

### 5.3 Chaîne de traitement (`core/`)

**Génération du canal**

- `eva_profile.m` — retourne les retards et puissances du profil EVA
  (TS 36.104 : 9 trajets, 0 à 2 510 ns, gains 0 à −16,9 dB), pour `P` ∈ {1, 3, 6, 9}.
- `generate_dd_channel.m` — tire les gains de Rayleigh et les décalages
  Doppler ν_p = (v/c)·f_c·cos θ_p avec θ_p uniforme sur [0, π]. **Un nouveau
  tirage est effectué à chaque trame.**
- `build_dd_channel_matrix.m` — assemble la matrice creuse **H** (NM × NM) de la
  relation entrée-sortie délai-Doppler, avec étalement Doppler fractionnaire
  sur q ∈ [−N_i, N_i] pondéré par un noyau de type sinus cardinal normalisé.

**Transformées**

- `isfft2_otfs.m` — `ifft(fft(Xdd,[],2),[],1)/sqrt(N·Msc)`
- `sfft2_otfs.m` — `ifft(fft(Xtf,[],1),[],2)·sqrt(N·Msc)` — inverse exacte
- `otfs_modulate.m` / `otfs_demodulate.m` — chaîne complète ISFFT → Heisenberg →
  CP, et son inverse. **Voir §12 : ces fonctions ne sont pas dans le chemin
  critique du calcul de BER.**

**Détection**

- `lmmse_detector.m` — résout x̂ = (HᴴH + σ²I)⁻¹Hᴴy par résolution creuse
  directe. **Seul détecteur employé pour les BER publiés.**
- `mp_detector.m` — détecteur à passage de messages (approximation gaussienne
  de l'interférence, 20 itérations). Fourni mais non utilisé, cf. §12.

**Références comparatives**

- `ofdm_chain.m` — OFDM avec égalisation par symbole, réponse de canal évaluée
  au **centre de chaque symbole OFDM** (CSI parfaite Doppler-aware, pour une
  comparaison symétrique avec OTFS).
- `sc_fde_chain.m` — Single-Carrier avec égalisation dans le domaine fréquentiel.

**Métriques**

- `simulate_ber_point.m` — boucle Monte Carlo d'un point ; retourne la ligne
  standard à 17 colonnes.
- `complexity_energy_model.m` — coûts analytiques :
  OFDM-ZF = 5·log₂(Msc)·2 + 10 = **60** ; SC-FDE = 3×60 = **180** ;
  OTFS-MP = n_iter·S·M_Q = 20×27×4 = **2 160** ;
  OTFS-LMMSE = NM·S² = 512×27² = **373 248**, avec S = P(2N_i+1) = 27.
- `spectral_efficiency_cp_rcp.m` — η_CP = Msc/(Msc+l_CP) = 32/34 = 94,1 % ;
  η_RCP = NM/(NM+l_CP) = 512/514 = 99,6 %.

### 5.4 Tracé (`plots/`)

| Fichier | Rôle |
|---|---|
| `plot_ber_curves.m` | Courbes BER semilogy. Échelle Y **fixée à [1e−8, 1] pour toutes les figures**, plancher Monte Carlo affiché en ligne pointillée. Couleurs : OTFS vert, OFDM bleu, SC rouge, CP bleu, RCP orange. |
| `plot_ber_histograms.m` | Histogrammes groupés à Eb/N0 fixé. **Toutes les hauteurs et étiquettes sont lues dans la table** — aucune valeur codée en dur. Les BER nuls sont tracés au niveau du plancher et étiquetés `<plancher`. |
| `plot_S9_complexity_energy.m` | Figure S9 en deux panneaux (coût, énergie). Lit la table S9. Par défaut **3 barres** (OFDM, SC, OTFS-LMMSE) ; l'argument `includeMP=true` en affiche 4. |
| `plot_spectral_efficiency.m` | Efficacité spectrale CP vs RCP. |

### 5.5 Tests (`tests/`)

`run_all_tests.m` regroupe cinq tests en sous-fonctions locales :

1. Mapping/demapping QAM (4, 16, 64) sans perte, puissance moyenne unitaire
2. Inversibilité exacte ISFFT ↔ SFFT (erreur < 1e−10)
3. Insertion/retrait du préfixe cyclique, modes CP et RCP
4. Cohérence dimensionnelle des trois chaînes + transparence du couple
   modulateur/démodulateur OTFS en canal idéal
5. Conformité du BER AWGN à la courbe théorique 4-QAM (rapport dans [0,5 ; 2,0])

---

## 6. Les neuf scénarios

Chaque scénario croise ses variables propres avec **11 points**
Eb/N₀ ∈ {0, 2, 4, …, 20} dB.

| ID | Script | Objectif | Variable balayée | Lignes CSV |
|---|---|---|---|---|
| S1 | `run_S1_awgn_validation.m` | Validation du simulateur en AWGN pur (P=1, v=0, N_i=0) | Eb/N₀ | 11 |
| S2 | `run_S2_eva_reference_120kmh.m` | Référence EVA à 120 km/h | Eb/N₀ | 11 |
| S3 | `run_S3_waveform_speed_comparison.m` | Comparaison des 3 formes d'onde | v ∈ {30, 120, 500} km/h | 99 |
| S4 | `run_S4_path_count_impact.m` | Rôle de la diversité multi-trajets | P ∈ {1, 3, 6, 9} | 132 |
| S5 | `run_S5_delay_spread_impact.m` | Sensibilité à l'étalement des retards | τ_max ∈ {0,5 ; 1,0 ; 2,51 ; 5,0} µs | 132 |
| S6 | `run_S6_extreme_doppler_leo.m` | Stress test Doppler extrême (proxy LEO) | v ∈ {500, 1 000, 27 000} km/h | 99 |
| S7 | `run_S7_qam_order_impact.m` | Effet de l'ordre de modulation | M_Q ∈ {4, 16, 64} | 99 |
| S8 | `run_S8_cp_vs_rcp_otfs.m` | CP-OTFS contre RCP-OTFS | `cp_mode` × v ∈ {120, 500} km/h | 44 |
| S9 | `run_S9_complexity_energy.m` | Coût de calcul et énergie (analytique) | forme d'onde / détecteur | 4 |

**Vérification arithmétique :** S3 = 3 formes d'onde × 3 vitesses × 11 = 99 ✓ ;
S4 = 3 × 4 × 11 = 132 ✓ ; S8 = 2 modes × 2 vitesses × 11 = 44 ✓.

---

## 7. Format des fichiers de résultats

### 7.1 Fichiers de la campagne publiée

Ces neuf fichiers sont les **données brutes du mémoire**. Ils ne doivent jamais
être modifiés ni écrasés.

```
results/csv/S1_awgn_validation_20260614_212717.csv
results/csv/S2_eva_reference_120kmh_20260614_212717.csv
results/csv/S3_waveform_speed_comparison_20260629_160548.csv
results/csv/S4_path_count_impact_20260629_160548.csv
results/csv/S5_delay_spread_impact_20260629_160548.csv
results/csv/S6_extreme_doppler_leo_20260629_160548.csv
results/csv/S7_qam_order_impact_20260629_160548.csv
results/csv/S8_cp_vs_rcp_otfs_20260629_160548.csv
results/csv/S9_complexity_energy_20260629_160548.csv
```

> **Deux campagnes, et c'est voulu.** S1 et S2 portent l'horodatage du
> **14 juin 2026**, les sept autres celui du **29 juin 2026**. Le correctif
> appliqué le 29 juin portait exclusivement sur l'égalisation OFDM et SC-FDE
> (`ofdm_chain.m`, `sc_fde_chain.m`). Or S1 (AWGN, OTFS seul) et S2 (référence
> EVA, OTFS seul) n'impliquent ni OFDM ni SC : ils ne sont pas concernés par ce
> correctif et n'ont donc pas été rejoués. Réutiliser leurs CSV du 14 juin est
> méthodologiquement correct.

### 7.2 Schéma des colonnes

Séparateur virgule, fin de ligne CRLF, encodage UTF-8.

| # | Colonne | Type | Description |
|---|---|---|---|
| 1 | `scenario_id` | chaîne | Identifiant du scénario (`S1` … `S9`) |
| 2 | `waveform` | chaîne | `OTFS`, `OFDM`, `SC` (S9 : `OTFS-MP`, `OTFS-LMMSE`) |
| 3 | `cp_mode` | chaîne | `CP`, `RCP` ou `NA` |
| 4 | `speed_kmh` | entier | Vitesse relative du mobile (km/h) |
| 5 | `qam_order` | entier | Ordre de modulation M_Q |
| 6 | `P` | entier | Nombre de trajets du canal |
| 7 | `tau_max_us` | réel | Étalement maximal des retards (µs) |
| 8 | `EbN0_dB` | entier | Rapport Eb/N₀ (dB) |
| 9 | `BER` | réel | TEB estimé (`0` = aucune erreur observée, cf. §11.2) |
| 10 | `Nbits` | entier | Nombre total de bits simulés à ce point |
| 11 | `Nerrors` | entier | Nombre de bits erronés observés |
| 12 | `CI95_low` | réel | Borne inférieure de l'IC binomial à 95 % |
| 13 | `CI95_high` | réel | Borne supérieure de l'IC binomial à 95 % |
| 14 | `runtime_s` | réel | Temps de calcul du point (s) |
| 15 | `spectral_efficiency` | réel | Efficacité spectrale (bit/s/Hz) |
| 16 | `complexity_ops_per_symbol` | entier | Coût analytique (opérations/symbole) |
| 17 | `energy_per_bit_J` | réel | Énergie estimée par bit (J) |

> **Exception :** `S1_awgn_validation_*.csv` comporte une **18ᵉ colonne**,
> `theoretical_BER`, qui contient la courbe théorique 4-QAM utilisée pour la
> validation. Aucun autre fichier ne la possède.

`NaN` signale un champ non applicable : S9 est purement analytique et ne
produit ni BER ni comptage de bits.

---

## 8. Procédures d'exécution

### 8.1 Régénérer les figures (recommandé — 1 minute)

```matlab
>> startup_otfs_project
>> plot_all_from_csv
```

Produit dans `results/figures/` :

- **Courbes BER** : `fig_S1_awgn`, `fig_S2_reference`, `fig_S3_vitesses`,
  `fig_S4_trajets`, `fig_S5_retard`, `fig_S6_doppler`, `fig_S7_modulation`,
  `fig_S8_cp_rcp`
- **Histogrammes** : `hist_S3_vitesses`, `hist_S4_trajets`, `hist_S5_retard`,
  `hist_S6_doppler`, `hist_S7_modulation`
- **Efficacité spectrale** : `fig_S8_cp_rcp_spectral_efficiency`
- **Coût / énergie** : `fig_S9_complexite`

Chaque figure est écrite en `.png` (300 dpi) et en `.fig`. Le script termine par
un **tableau de contrôle** des valeurs de BER à 20 dB, à comparer au texte du
mémoire.

### 8.2 Test rapide de la chaîne (2 minutes)

```matlab
>> run_all_tests
>> main_run_all("fast_test")     % 100 trames par point
```

Le mode `fast_test` ne reproduit **pas** les résultats publiés : il ne sert qu'à
vérifier que la chaîne s'exécute de bout en bout.

### 8.3 Campagne complète (≈ 12 heures)

```matlab
>> main_run_all("publication")   % 30 000 trames par point
>> verify_results                 % compare à la campagne de référence
```

`verify_results` compare point par point, par recouvrement des intervalles de
confiance à 95 %. Voir §11.1 pour comprendre pourquoi une égalité stricte n'est
pas attendue.

### 8.4 Un scénario isolé

```matlab
>> p = default_params("publication");
>> p = validate_params(p);
>> T = run_S6_extreme_doppler_leo(p);
```

---

## 9. Correspondance figures ↔ code ↔ données

| Figure du mémoire | Produite par | À partir de |
|---|---|---|
| `fig_S1_awgn.png` | `plot_all_from_csv` (tracé dédié) | `S1_awgn_validation_20260614_212717.csv` |
| `fig_S2_reference.png` | `plot_ber_curves` | `S2_eva_reference_120kmh_20260614_212717.csv` |
| `fig_S3_vitesses.png` | `plot_ber_curves` | `S3_waveform_speed_comparison_20260629_160548.csv` |
| `hist_S3_vitesses.png` | `plot_ber_histograms` | idem |
| `fig_S4_trajets.png` | `plot_ber_curves` | `S4_path_count_impact_20260629_160548.csv` |
| `hist_S4_trajets.png` | `plot_ber_histograms` | idem |
| `fig_S5_retard.png` | `plot_ber_curves` | `S5_delay_spread_impact_20260629_160548.csv` |
| `hist_S5_retard.png` | `plot_ber_histograms` | idem |
| `fig_S6_doppler.png` | `plot_ber_curves` | `S6_extreme_doppler_leo_20260629_160548.csv` |
| `hist_S6_doppler.png` | `plot_ber_histograms` | idem |
| `fig_S7_modulation.png` | `plot_ber_curves` | `S7_qam_order_impact_20260629_160548.csv` |
| `hist_S7_modulation.png` | `plot_ber_histograms` | idem |
| `fig_S8_cp_rcp.png` | `plot_ber_curves` | `S8_cp_vs_rcp_otfs_20260629_160548.csv` |
| `fig_S8_cp_rcp_spectral_efficiency.png` | `plot_spectral_efficiency` | idem |
| `fig_S9_complexite.png` | `plot_S9_complexity_energy` | `S9_complexity_energy_20260629_160548.csv` |

**Aucune valeur numérique n'est saisie manuellement dans le code de tracé.**
Hauteurs de barres, étiquettes, plancher Monte Carlo : tout est calculé à partir
des colonnes du CSV. Une figure ne peut donc pas diverger de la donnée dont elle
est issue.

---

## 10. Résultats de référence

Valeurs à **Eb/N₀ = 20 dB**, lues dans les CSV du dépôt.

### 10.1 Comparaison des formes d'onde (S3)

| Vitesse | OTFS | OFDM | SC-FDE |
|---|---|---|---|
| 30 km/h | < 3,26×10⁻⁸ (plancher, 0 erreur) | 4,55×10⁻⁴ | 3,45×10⁻³ |
| 120 km/h | 1,40×10⁻⁶ (43 erreurs) | 1,67×10⁻³ | 4,01×10⁻³ |
| 500 km/h | 3,26×10⁻⁷ (10 erreurs) | 1,18×10⁻² | 1,46×10⁻² |

### 10.2 Doppler extrême (S6)

| Vitesse | OTFS | OFDM | SC-FDE |
|---|---|---|---|
| 500 km/h | 5,21×10⁻⁷ | 1,17×10⁻² | 1,46×10⁻² |
| 1 000 km/h | 5,86×10⁻⁷ | 3,91×10⁻² | 4,53×10⁻² |
| 27 000 km/h | 6,84×10⁻⁷ | 4,80×10⁻¹ | 4,78×10⁻¹ |

### 10.3 Nombre de trajets (S4)

| P | OTFS | OFDM | SC-FDE |
|---|---|---|---|
| 1 | < plancher (0 err.) | < plancher (0 err.) | < plancher (0 err.) |
| 3 | 1,95×10⁻⁷ | 1,78×10⁻³ | 1,16×10⁻² |
| 6 | 8,46×10⁻⁷ | 2,09×10⁻³ | 1,34×10⁻² |
| 9 | 8,46×10⁻⁷ | 1,66×10⁻³ | 3,99×10⁻³ |

### 10.4 Étalement des retards (S5)

| τ_max | OTFS | OFDM | SC-FDE |
|---|---|---|---|
| 0,5 µs | 2,10×10⁻⁵ | 1,44×10⁻³ | 1,45×10⁻³ |
| 1,0 µs | 1,87×10⁻⁵ | 1,47×10⁻³ | 1,45×10⁻³ |
| 2,51 µs | 1,63×10⁻⁶ | 1,68×10⁻³ | 3,98×10⁻³ |
| 5,0 µs | 5,53×10⁻⁷ | 1,80×10⁻³ | 5,80×10⁻³ |

### 10.5 Ordre de modulation (S7)

| M_Q | OTFS | OFDM | SC-FDE |
|---|---|---|---|
| 4-QAM | 9,44×10⁻⁷ | 1,68×10⁻³ | 3,99×10⁻³ |
| 16-QAM | 2,20×10⁻⁴ | 4,57×10⁻³ | 1,34×10⁻² |
| 64-QAM | 4,24×10⁻³ | 1,25×10⁻² | 2,83×10⁻² |

### 10.6 CP contre RCP (S8)

| Mode | Vitesse | BER | IC 95 % | η (bit/s/Hz) |
|---|---|---|---|---|
| CP | 120 km/h | 7,49×10⁻⁷ | [4,43 ; 10,5]×10⁻⁷ | 1,88235 (94,1 %) |
| RCP | 120 km/h | 1,76×10⁻⁶ | [1,29 ; 2,23]×10⁻⁶ | 1,99222 (99,6 %) |
| CP | 500 km/h | 4,56×10⁻⁷ | [2,17 ; 6,94]×10⁻⁷ | 1,88235 (94,1 %) |
| RCP | 500 km/h | 4,23×10⁻⁷ | [1,93 ; 6,53]×10⁻⁷ | 1,99222 (99,6 %) |

### 10.7 Coût de calcul et énergie (S9)

| Système / Détecteur | Opérations/symbole | Énergie/bit | Coût relatif |
|---|---|---|---|
| OFDM-ZF | 60 | 3,00×10⁻¹¹ J | 1 × |
| SC-FDE | 180 | 9,00×10⁻¹¹ J | 3 × |
| OTFS-MP | 2 160 | 1,08×10⁻⁹ J | 36 × |
| **OTFS-LMMSE** | **373 248** | **1,87×10⁻⁷ J** | **6 221 ×** |

### 10.8 Gain en dB

Le gain se mesure par l'**écart horizontal** d'Eb/N₀ nécessaire pour atteindre
un **même** BER cible :

- **À 30 km/h, cible 10⁻³** : OTFS atteint la cible à **9,4 dB**, OFDM à
  **16,4 dB** → gain de **7,0 dB**.
- **À 500 km/h, cible 10⁻²** : OTFS atteint la cible à **8,0 dB** ; OFDM ne
  l'atteint **jamais** dans la plage simulée (son minimum est 1,18×10⁻² à
  20 dB). Le gain est donc **supérieur à 12 dB** — c'est une borne inférieure
  (20 − 8,0), et non une mesure.

---

## 11. Reproductibilité  

### 11.1 Graine aléatoire — point important

Le générateur pseudo-aléatoire est initialisé **une seule fois**, au début de
la campagne, dans `config/default_params.m` :

```matlab
params.seed = 2026;
rng(params.seed, 'twister');
```

**Il n'y a pas de graine par point de simulation.** Trois conséquences qu'un
lecteur doit connaître :

1. Les résultats dépendent de l'**ordre d'exécution** de la campagne. Exécuter
   S3 isolément ne redonne pas le CSV publié, car le générateur ne se trouve
   pas au même endroit dans son flux.
2. Deux exécutions complètes de `main_run_all("publication")` donnent des CSV
   **proches mais non identiques** au bit près.
3. Trois scénarios simulent la même configuration nominale (OTFS, 120 km/h,
   P = 9, 4-QAM, 20 dB) et donnent trois valeurs différentes :

   | Scénario | BER | IC 95 % | Erreurs |
   |---|---|---|---|
   | S3 | 1,40×10⁻⁶ | [0,98 ; 1,82]×10⁻⁶ | 43 |
   | S4 | 8,46×10⁻⁷ | [0,52 ; 1,17]×10⁻⁶ | 26 |
   | S7 | 9,44×10⁻⁷ | [0,60 ; 1,29]×10⁻⁶ | 29 |

   Les trois intervalles de confiance se recouvrent : l'écart est
   **statistiquement non significatif** et reflète la variance Monte Carlo
   attendue dans un régime à faible comptage d'erreurs.

**Le critère de reproduction correct est donc le recouvrement des intervalles
de confiance à 95 %, et non l'égalité numérique.** C'est ce que met en œuvre
`verify_results.m`.

*Amélioration identifiée pour une version future : appeler
`rng(seed_base + f(scenario, point), 'twister')` en tête de
`simulate_ber_point.m` rendrait chaque point reproductible indépendamment de
l'ordre d'exécution.*

### 11.2 Plancher de résolution Monte Carlo

Avec N_MC = 3×10⁴, N = 16, Msc = 32 et une 4-QAM :

```
N_bits = N_MC × N × Msc × log2(M_Q) = 3,072×10⁷
```

Une valeur `BER = 0` **ne signifie pas** un taux d'erreur nul, mais seulement :

```
BER < 1 / N_bits = 3,26×10⁻⁸
```

Les points concernés sont exactement ceux avec `Nerrors = 0`. Sur les figures,
ils sont tracés au niveau du plancher, matérialisé par une ligne pointillée.

### 11.3 Exécution séquentielle

Le projet **n'utilise aucun `parfor`**. Le champ `params.useParallel` est
calculé dans `default_params.m` mais n'est exploité nulle part. La Parallel
Computing Toolbox n'est donc pas nécessaire, et son absence ne change ni les
résultats ni le temps d'exécution.

---

## 12. Choix de modélisation à connaître avant de lire les résultats

Ces quatre points ne sont pas des défauts : ce sont des choix assumés. Mais ils
doivent être connus pour interpréter correctement les courbes.

### 12.1 La chaîne BER OTFS passe par la matrice DD équivalente

`simulate_ber_point.m` construit directement la matrice creuse **H** via
`build_dd_channel_matrix.m` et calcule `y = H·x`. Les fonctions
`otfs_modulate.m` et `otfs_demodulate.m` **ne sont pas dans le chemin critique**
du calcul de BER : elles sont validées séparément par `run_all_tests`
(transparence en canal idéal, inversibilité exacte ISFFT/SFFT).

Ce choix est standard dans la littérature OTFS (Raviteja *et al.*, 2018) : il
évite l'accumulation d'erreurs numériques de la double transformée et réduit
fortement le temps de calcul. La relation entrée-sortie DD est mathématiquement
équivalente.

### 12.2 CP et RCP ne diffèrent pas en BER, par construction

La matrice **H** est assemblée à l'identique pour les modes `CP` et `RCP` : le
paramètre `cpMode` n'intervient que dans `spectral_efficiency_cp_rcp.m`.

L'écart de BER observé en S8 est donc **du bruit Monte Carlo**, pas un effet
physique — ce que confirme le fort recouvrement des intervalles de confiance
(§10.6). La différence réelle et significative entre les deux variantes est
l'**efficacité spectrale** : 94,1 % contre 99,6 %, soit +5,8 points.

### 12.3 Les retards sont remis à l'échelle quand P < 9

Dans `eva_profile.m` :

```matlab
delays_ns = delays_ns * (tauMaxUs * 1000 / max(delays_ns));
```

Pour P = 9, le facteur vaut 2510/2510 = 1 : le profil EVA est utilisé tel quel.
Pour P < 9, les retards sont **étirés** afin de conserver le même étalement
maximal τ_max = 2,51 µs. À P = 3, le facteur est 2510/150 ≈ 16,7 et les retards
deviennent {0 ; 502 ; 2 510} ns.

Le scénario S4 isole donc l'effet du **nombre de trajets à étalement constant**,
et non celui d'une troncature du profil EVA. C'est le comportement voulu — il
sépare la diversité de l'étalement, ce dernier étant étudié séparément en S5.

### 12.4 Le détecteur MP est fourni mais non utilisé

`mp_detector.m` est implémenté et fonctionnel (`params.detector = 'MP'` l'active
dans `simulate_ber_point.m`), mais **aucun BER publié ne l'utilise**. Sa
convergence se dégrade sur grille réduite à Doppler fractionnaire, pour un
nombre de trajets élevé et pour les modulations d'ordre supérieur.

Le fichier `S9_complexity_energy_*.csv` contient malgré tout une ligne
`OTFS-MP` : c'est un **coût analytique de référence**, calculé par
`mp_complexity_model.m`, qui montre qu'un détecteur à passage de messages
ramènerait le surcoût de 6 221 × à **36 ×** l'égalisation OFDM. Cette ligne est
conservée dans les données brutes par honnêteté, mais exclue par défaut de la
figure `fig_S9_complexite`, puisqu'elle ne correspond à aucune courbe de BER de
ce travail. C'est une piste d'optimisation identifiée en perspective, non un
résultat de simulation.

---

## 13. Limites du périmètre

- **CSI parfaite** : aucune estimation de canal n'est simulée. Les performances
  publiées constituent une **borne supérieure non codée**.
- **Aucun codage correcteur** : ni LDPC, ni code polaire, ni turbo-code.
- **Grille réduite** (NM = 512) : retenue pour maintenir le coût du LMMSE
  compatible avec le budget de calcul. Les tendances comparatives sont
  préservées ; les valeurs absolues de BER ne sont pas transposables à une
  grille NR complète.
- **Scénario S6 à 27 000 km/h** : stress test exploratoire. Le profil EVA sert
  de *proxy* en l'absence de modèle de canal LEO validé, et l'espacement de
  15 kHz n'est pas la numérologie adaptée à un système NTN opérationnel.
  `validate_params.m` émet d'ailleurs un avertissement explicite dans ce cas.
- **Coûts analytiques, non mesurés** : les valeurs de S9 sont des comptages
  d'opérations, pas un profilage CPU.
- **Aucune validation matérielle** : pas de plateforme SDR/USRP disponible au
  laboratoire.

---

## 14. Licence et citation

Code sous **licence MIT** (`LICENSE`). Données de simulation
(`results/csv/`) sous **CC BY 4.0**.

```bibtex
@mastersthesis{Konate2026OTFS,
  author  = {KONATE, Abdoul Kayoum},
  title   = {{\'E}valuation des performances de la modulation {OTFS} pour les
             communications {6G} {\`a} forte mobilit{\'e}},
  school  = {Université Joseph KI-ZERBO, UFR-SEA},
  address = {Ouagadougou, Burkina Faso},
  year    = {2026},
  type    = {Mémoire de Master},
  note    = {Laboratoire LAMI. Code et données :
             \url{https://github.com/KONATE226/OTFS_6G_MATLAB_R2024}}
}
```

**Contact :** [@KONATE226](https://github.com/KONATE226) — questions et
signalements via les *issues* du dépôt.
