# Neovim

Configuration portable pour **Neovim stable 0.12+**, avec [Catppuccin Latte](https://github.com/catppuccin/nvim), le thème clair. Les types de retour explicites reconnus en C/C++, Go, Python, PHP et TypeScript/TSX ressortent en jaune gras.

Le dépôt contient uniquement la configuration, les exemples et les tests Neovim. Il ne contient pas les plugins téléchargés, les exécutables, les réglages locaux, les licences ni les données de session.

## Installation

### Ubuntu (natif ou WSL)

Installer Neovim 0.12+ et Git, puis cloner la configuration. Si une configuration existe déjà, elle est déplacée vers une sauvegarde :

```bash
config_root="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$config_root"
if [ -e "$config_root/nvim" ] || [ -L "$config_root/nvim" ]; then
  mv "$config_root/nvim" "$config_root/nvim-backup-$(date +%Y%m%d-%H%M%S)"
fi
git clone https://github.com/ben-ju/neovim-config.git "$config_root/nvim"
nvim
```

Ce dépôt n'installe pas Neovim lui-même. Au premier lancement, les plugins manquants sont récupérés depuis les dépôts de leurs éditeurs aux révisions de `lazy-lock.json`.

### Windows

Installer Neovim 0.12+ et Git, puis lancer dans PowerShell :

```powershell
$config = Join-Path $env:LOCALAPPDATA "nvim"
if (Test-Path -LiteralPath $config) {
    Move-Item -LiteralPath $config -Destination "$config-backup-$(Get-Date -Format yyyyMMdd-HHmmss)"
}
git clone https://github.com/ben-ju/neovim-config.git $config
nvim
```

Pour préparer aussi le projet C/WinAPI avec Visual Studio, depuis un PowerShell ouvert dans le dossier de configuration :

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-windows.ps1
```

Le script sauvegarde l'ancienne configuration, installe celle-ci dans `%LOCALAPPDATA%\nvim`, initialise les outils C et construit un exemple dans `%USERPROFILE%\source\nvim-c-test`. Il ne change pas la politique d'exécution permanente de PowerShell. Neovim 0.12+, Git, Python et Visual Studio avec les outils C/C++ et le SDK Windows doivent déjà être installés.

Double-cliquer ensuite sur `source\nvim-c-test\edit.cmd` pour ouvrir l'exemple. Le lanceur charge l'environnement Visual Studio automatiquement : il n'est plus nécessaire de chercher Developer PowerShell dans le menu Démarrer.

Pour ouvrir un autre projet :

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\nvim\start-c.ps1" "C:\Dev\MonProjet"
```

Pour compiler l'exemple depuis Developer PowerShell, exécuter `.\build.ps1`. Depuis Neovim ouvert par le lanceur :

```vim
:!powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

Le script produit aussi `build\compile_commands.json`, utilisé par clangd pour retrouver les options et les en-têtes du SDK.

Pour les icônes, installer [JetBrainsMono Nerd Font Mono](https://www.nerdfonts.com/font-downloads) sur la machine qui affiche le terminal. Dans Windows Terminal : **Paramètres → Profils → Valeurs par défaut → Apparence → Police**, choisir **JetBrainsMono NFM** (nom Windows de la variante Mono). Ce réglage s'applique aussi aux sessions WSL ouvertes dans ce terminal, sauf si leur profil impose une autre police.

Sous Ubuntu natif, choisir **JetBrainsMono Nerd Font Mono** dans les préférences du terminal. Les installeurs du dépôt n'installent pas cette police et ne modifient pas les préférences du terminal.

### Outils

Installer Git, ripgrep, Node.js stable, Python et Go dans chaque environnement utilisé. Pour les outils et parseurs, prévoir `curl`, `tar` et un compilateur C. Sous Windows, lancer Neovim depuis un Developer PowerShell/Command Prompt de Visual Studio avec les outils C/C++ et le SDK Windows ; sous Ubuntu, `build-essential` fournit le compilateur.

Au premier lancement, les plugins manquants sont téléchargés aux révisions verrouillées. Exécuter ensuite :

```vim
:ToolsInstall
```

Cette commande consulte les versions stables auprès des éditeurs (GitHub Releases, npm, PyPI et proxy Go) et utilise Mason pour installer les outils absents ou obsolètes. Pour limiter la sélection, par exemple : `:ToolsInstall clangd clang-format`. Attendre la fin dans `:Mason`, redémarrer Neovim, puis :

```vim
:ParsersInstall
```

Les parseurs nécessitent `tree-sitter-cli` 0.26.1 ou plus récent, installé par la commande précédente, et un compilateur C accessible. `:checkhealth` aide à vérifier les prérequis. Les installations Windows et WSL ne partagent pas leurs exécutables ni leurs parseurs compilés.

Les plugins, outils et parseurs sont isolés dans le sous-dossier `minimal/` du répertoire de données Neovim.

## Langages

| Usage | Serveurs et formatage |
|---|---|
| C/C++ | clangd, clang-format |
| Go | gopls, goimports puis gofmt |
| Python | Pyright pour la complétion et les types, Ruff pour le lint et le formatage |
| PHP | Intelephense ; Pint ou PHP-CS-Fixer si disponibles avec PHP local, sinon formatage Intelephense |
| JavaScript, TypeScript, Node, React | vtsls, Prettier, ESLint si le projet est configuré |
| Vue | vue-language-server et vtsls avec le plugin TypeScript Vue |
| HTML, CSS/SCSS | Serveurs HTML/CSS, Prettier |
| Blade | Coloration, assistance HTML/PHP et blade-formatter |
| Twig | Twiggy ; Twig-CS-Fixer si installé et PHP accessible |
| Tailwind | Serveur Tailwind |
| JSON, YAML | Serveurs dédiés, Prettier |
| Lua | lua-language-server, StyLua |

Les serveurs ne sont activés que si leur exécutable est disponible. Relancer Neovim après leur installation. Aucun serveur supplémentaire déjà présent dans Mason n'est activé implicitement.

Les serveurs tournent côté éditeur, indépendamment de Docker. `vendor/` et `node_modules/` doivent être visibles depuis cet environnement. Les exécutables de `node_modules/` installés uniquement pour Linux ne sont pas forcément utilisables sous Windows : Prettier peut utiliser celui fourni par Mason.

La complétion PHP générale ne couvre pas toutes les conventions dynamiques Laravel/Symfony. L'assistance PHP dans Blade reste dépendante de ce qu'Intelephense comprend du template.

Pour Python, `.venv/bin/python` sous Linux et `.venv/Scripts/python.exe` sous Windows sont détectés à la racine du projet. Les dépendances uniquement présentes dans un conteneur Python ne deviennent pas visibles automatiquement.

### Licence Intelephense

Ne pas mettre la licence dans ce dépôt. Intelephense accepte son emplacement personnel habituel :

- Windows : `%USERPROFILE%\intelephense\licence.txt`
- WSL : `~/intelephense/licence.txt`

Le fichier contient uniquement la clé. On peut aussi définir `INTELEPHENSE_LICENSE_KEY` dans l'environnement avant de lancer Neovim. Redémarrer le serveur après ajout de la licence.

### WinAPI et Visual Studio

Neovim reste l'éditeur ; Visual Studio assure la compilation et le débogage dans la VM. clangd doit connaître les en-têtes du SDK Windows, les macros et les options du projet. Un `compile_commands.json` correspondant au build est préférable lorsqu'il est disponible.

Sans base de compilation, clangd utilise sous Windows les répertoires `INCLUDE` fournis par l'environnement Visual Studio, sans chemins SDK codés en dur. Une base de compilation reste prioritaire et nécessaire pour reproduire exactement les macros et options d'un projet existant. Le lanceur `start-c.ps1` fournit automatiquement cet environnement.

### Formatage

Le formatage s'exécute avant sauvegarde, avec un délai maximal de deux secondes, et reste disponible via `:Format`. `:FormatToggle` désactive ou réactive l'automatisme pour le buffer courant.

Prettier privilégie l'exécutable local au projet. Les fichiers de configuration des formateurs restent propres aux projets. Sans PHP local, le formatage PHP utilise Intelephense ; il ne remplace pas les règles personnalisées de Pint/PHP-CS-Fixer dans Docker. Twig-CS-Fixer nécessite PHP et une installation accessible ; sans formateur ou serveur compatible, aucun formatage Twig n'est effectué.

## Raccourcis

Le préfixe est **Espace** (`<leader>`). En mode normal, appuyer dessus et patienter 250 ms pour voir les raccourcis dans WhichKey ; les groupes se développent en tapant leur lettre. `Espace ?` ouvre directement l'aide. Les raccourcis liés au serveur de langage apparaissent quand celui-ci est attaché au fichier.

### Fichiers et fenêtres

Tous ces raccourcis s'utilisent en mode normal (`Échap` pour quitter l'insertion).

Les longues lignes de code passent visuellement à la ligne en conservant leur indentation et en privilégiant les coupures entre les mots. Aucun retour à la ligne n'est ajouté au fichier. `gj` / `gk` permettent de descendre / monter d'une ligne affichée.

| Raccourci | Action |
|---|---|
| `Espace ff` | Chercher un fichier |
| `Espace fg` | Chercher du texte dans le projet |
| `Espace f/` | Chercher une ligne du fichier courant |
| `Espace fr` | Fichiers récents |
| `Espace fp` | Copier le chemin absolu du fichier courant |
| `Espace fs` | Chercher une fonction par son nom dans le fichier courant |
| `Espace fb` | Buffers ouverts |
| `Espace fh` | Chercher dans l'aide |
| `Espace e` | Ouvrir/fermer l'explorateur sur le fichier courant |
| `Shift-h` / `Shift-l` | Buffer précédent / suivant |
| `Ctrl-^` (souvent `Ctrl-6`) | Revenir au dernier buffer utilisé |
| `Espace bd` | Fermer le buffer en conservant les fenêtres ; confirmation si modifié |
| `Ctrl-h/j/k/l` | Aller à la fenêtre gauche/bas/haut/droite |
| `Espace wv` / `Espace ws` | Diviser verticalement / horizontalement |
| `Espace wd` / `Espace wo` | Fermer la fenêtre / ne garder que celle-ci |
| `Espace w=` | Équilibrer la taille des fenêtres |
| `Ctrl-w`, puis `+` / `-` / `>` / `<` | Redimensionner la fenêtre |

Les recherches partent du dossier de travail : ouvrir Neovim depuis la racine du projet, ou utiliser `:cd chemin/du/projet`. La recherche de texte nécessite ripgrep ; les fichiers ignorés par Git et cachés ne sont pas inclus par défaut avec ripgrep.

Dans les listes de recherche : taper pour filtrer, `Ctrl-n/p` pour naviguer, `Entrée` pour ouvrir, `Échap` pour annuler, `Tab` pour l'aperçu, `Shift-Tab` pour l'aide. `Ctrl-v` ouvre dans une division verticale, `Ctrl-s` dans une division horizontale et `Ctrl-t` dans un onglet. `Ctrl-x` marque un résultat ; `Alt-Entrée` envoie les résultats marqués dans la liste quickfix.

Dans l'explorateur : `h` remonte, `l` entre/ouvre, `L` ouvre et ferme l'explorateur, `q` ferme et `g?` affiche l'aide. Éditer les noms pour renommer, ajouter une ligne pour créer (`dossier/` pour un dossier), supprimer une ligne pour supprimer un fichier. `=` applique les changements après confirmation ; les suppressions passent par la corbeille du module. `q` ne valide pas les modifications en attente.

### Déplacements et édition

| Raccourci | Action |
|---|---|
| `h/j/k/l`, `w/b/e` | Caractères, lignes et mots |
| `0` / `^` / `$`, `gg` / `G` | Début / premier caractère / fin de ligne ; début / fin du fichier |
| `42G` | Aller à la ligne 42 |
| `Espace j`, puis un caractère | Sauter à une occurrence visible ; taper l’étiquette si plusieurs correspondent |
| `f` / `F`, puis un caractère | Aller au caractère suivant / précédent sur la ligne (`;` pour répéter, `,` en sens inverse) |
| `/texte`, `n` / `N`, `Échap` | Rechercher, occurrence suivante / précédente, effacer le surlignage |
| `*` / `#` | Rechercher le mot sous le curseur vers l'avant / l'arrière |
| `Ctrl-o` / `Ctrl-i` | Revenir après un saut / avancer dans l'historique des sauts |
| `Ctrl-d` / `Ctrl-u` | Demi-page et recentrage |
| `%`, `{` / `}` | Délimiteur correspondant ; paragraphe précédent / suivant |
| `Ctrl-Espace` (normal / visuel) | Sélectionner le nœud syntaxique, puis étendre au parent ; nécessite son parseur |
| `Retour arrière` (visuel) | Réduire la sélection syntaxique |
| `i` / `a`, `o` / `O`, `Échap` | Insérer avant / après ; nouvelle ligne dessous / dessus ; mode normal |
| `v` / `V` / `Ctrl-v` | Sélection par caractère / ligne / bloc |
| `y` / `d` / `c`, `p` / `P` | Copier / couper / remplacer la sélection ; coller après / avant |
| `yy` / `dd`, `ciw` / `ci"` | Copier / couper une ligne ; remplacer un mot / le contenu des guillemets |
| `u` / `Ctrl-r`, `.` | Annuler / rétablir ; répéter la dernière modification |
| `gcc` / `gc` en visuel | Commenter une ligne / la sélection |
| `>` / `<` en visuel | Indenter / désindenter |
| `:w`, `:q`, `:wq`, `:wa` | Sauvegarder, quitter, sauvegarder et quitter, sauvegarder tous les buffers |

Le presse-papiers système est utilisé hors SSH si un fournisseur est disponible (`:checkhealth vim.provider`). Sous Ubuntu, cela dépend notamment de `xclip`/`xsel` en X11 ou `wl-clipboard` en Wayland.

### Code, diagnostics et Git

| Raccourci | Action |
|---|---|
| `K` | Documentation du symbole |
| `gK` (normal) / `Ctrl-k` (insertion) | Signature ; `Ctrl-k` reste réservé à la fenêtre du haut en mode normal |
| `gd`, `gD`, `gr`, `gI`, `gy` | Définition, déclaration, références, implémentation, type |
| `Espace cr`, `Espace ca`, `Espace cs` | Renommage, actions de code, symboles du fichier |
| `Espace ss` | Chercher un symbole dans le projet |
| `Espace so` | Afficher/masquer le panneau des fonctions à droite |
| `Espace sf` | Entrer dans le panneau des fonctions |
| `Espace cf` (normal / visuel) | Formater le fichier / la sélection |
| `Espace uf` | Activer/désactiver le formatage automatique |
| `Espace uh` | Afficher/masquer les noms de paramètres et les types indiqués dans le fichier courant |
| `Espace cd`, `Espace sd` | Diagnostic sous le curseur, liste des diagnostics |
| `Espace cy` | Copier les messages complets des erreurs et avertissements de la ligne |
| `Espace se` | Chercher une erreur ou un avertissement dans le fichier courant |
| `[d` / `]d` | Erreur ou avertissement précédent / suivant dans le fichier courant |
| `:copen`, `[q` / `]q`, `:cclose` | Ouvrir la liste quickfix, résultat précédent / suivant, fermer la liste |
| `Espace gp`, `[h` / `]h` | Aperçu Git, modification précédente / suivante |
| `Espace cm` | Ouvrir Mason |

Le panneau des fonctions s'ouvre automatiquement sur les fichiers pris en charge et suit le fichier actif. Il affiche les fonctions, méthodes et leurs classes/structures via le parseur Tree-sitter ou le serveur de langage ; au moins l'un des deux doit être installé pour le langage courant. La fonction courante est surlignée.

Son en-tête affiche `E: 2 W: 1` pour les nombres d'erreurs et d'avertissements du fichier affiché, avec mise à jour automatique. Les messages détaillés restent dans le code pour ne pas encombrer le panneau. `Espace se` ouvre leur liste filtrable : taper pour chercher, `Ctrl-n/p` pour choisir, `Entrée` pour y aller. `[d` et `]d` parcourent ces diagnostics et reviennent au début/à la fin du fichier si nécessaire ; `3]d` avance de trois diagnostics. Ces raccourcis fonctionnent aussi depuis le panneau de droite et ciblent son fichier source. `Espace sd` conserve la liste des diagnostics du projet.

Dans le code, les fonctions, méthodes et constructeurs sont séparés par un trait et leur ligne de déclaration a un fond distinct. Ces repères sont purement visuels : ils ne modifient pas le fichier.

`Espace fs` ouvre une recherche limitée aux fonctions, méthodes et constructeurs du fichier courant, sans les autres symboles ni les fonctions des autres fichiers. Taper une partie du nom pour filtrer, `Ctrl-n/p` pour choisir, `Entrée` pour sauter à la définition, `Échap` pour annuler et `Tab` pour afficher l'aperçu.

Dans le panneau : `j` / `k` ou les flèches pour naviguer, `Entrée` pour aller à la définition sans fermer la liste, `h` / `l` pour replier/déplier une classe, `/nom` pour chercher et `q` pour fermer. `Ctrl-h` revient au code sans sauter. Après fermeture manuelle, le panneau reste masqué jusqu'à `Espace so` ou `Espace sf`.

### Complétion et snippets

En mode insertion :

| Raccourci | Action |
|---|---|
| `Ctrl-Espace` | Ouvrir les suggestions ou afficher/masquer leur documentation |
| `Ctrl-n` / `Ctrl-p` | Suggestion suivante / précédente |
| `Tab` | Champ suivant si un snippet est actif ; sinon accepter la suggestion, sinon indenter |
| `Shift-Tab` | Champ précédent du snippet |
| `Ctrl-y` | Accepter explicitement une suggestion, même dans un champ de snippet |
| `Ctrl-e` | Annuler la suggestion et fermer le menu |
| `Entrée` | Nouvelle ligne, sans accepter automatiquement une suggestion |
| `Ctrl-f` / `Ctrl-b` | Faire défiler la documentation de la suggestion |
| `Ctrl-k` | Afficher/masquer la signature |

Les snippets de **friendly-snippets** sont chargés par Blink avec le moteur natif de Neovim, sans LuaSnip supplémentaire. Taper un préfixe, choisir une suggestion de type `Snippet`, puis `Tab` pour développer. Compléter les champs avec `Tab` / `Shift-Tab` ; le dernier saut rejoint la position finale. L'ouverture automatique du menu est désactivée dans les champs pour ne pas gêner la navigation ; `Ctrl-Espace`, puis `Ctrl-y` permettent une complétion volontaire.

Les collections C/C++, Go, Python, PHP, JavaScript/TypeScript, React, Vue, HTML/CSS, Blade, Twig et Lua sont disponibles. Les snippets de documentation sont ajoutés pour C/C++, Python, PHP, Lua et JS/TS. TypeScript/TSX hérite aussi de JavaScript, Blade de PHP, Twig de HTML et Vue de HTML/CSS/TypeScript. Les collections déjà fournies par friendly-snippets ne sont pas rechargées inutilement par héritage.

Pour ajouter tes propres snippets, créer `snippets/<filetype>.json` dans le dossier de configuration au format VS Code (par exemple `c.json`, `php.json` ou `typescriptreact.json`), puis redémarrer Neovim. Un snippet contient `prefix`, `body` et éventuellement `description` ; `${1:nom}` définit un champ et `$0` la position finale.

La suggestion sélectionnée affiche automatiquement sa documentation. Les paramètres et le type de retour sont affichés si le serveur les fournit ; une déclaration sans commentaire peut n’avoir qu’une signature.

Les annotations en ligne sont activées par défaut quand le serveur de langage les fournit. Par exemple, sur `resize(800, 600)`, les noms `width:` et `height:` peuvent apparaître devant les arguments sans modifier le fichier. En JavaScript et TypeScript, les noms de paramètres sont limités aux arguments littéraux ; les types déduits des variables et des retours sont également demandés.

Les erreurs et avertissements sont affichés sous les lignes de code, sur toute la largeur de la fenêtre, avec retour automatique à la ligne pour les messages longs et les fenêtres étroites. Ils restent visibles sur la ligne du curseur, ailleurs dans le fichier et en mode insertion. Le rendu s'adapte au redimensionnement et à la division des fenêtres, sans modifier le fichier. Les nouveaux diagnostics sont reçus à la sortie du mode insertion. Le panneau de droite conserve seulement ses compteurs.

`Espace cy` copie les messages complets de la ligne du curseur, sans les couper ni modifier leurs retours à la ligne ; si plusieurs diagnostics sont présents, ils sont séparés par une ligne vide. Pour examiner un très long message, `Espace cd` ouvre les détails, puis une seconde pression entre dans la fenêtre : défiler avec `j/k`, sélectionner/copier normalement et fermer avec `q`. `Espace fp` copie le chemin absolu du fichier, y compris depuis le panneau des fonctions. Ces copies utilisent le presse-papiers système lorsqu'un fournisseur est disponible ; sinon elles restent dans le registre Vim, avec un message explicite.

## Maintenance

- `:Lazy restore` remet les plugins aux révisions de `lazy-lock.json`.
- `:Lazy update` effectue une mise à jour explicitement demandée ; tester avant de conserver le nouveau verrouillage.
- `:TSUpdate` aligne les parseurs sur le plugin installé.
- `:Mason` permet de gérer les outils. Le verrouillage des plugins ne verrouille pas les exécutables Mason ; leurs versions sont inscrites dans les reçus locaux de Mason.
- `:ConformInfo` indique le formateur choisi pour le fichier courant.
- `:checkhealth vim.lsp` permet de vérifier les serveurs.
- `:checkhealth which-key` vérifie les raccourcis ; l'absence de `nvim-web-devicons` est sans conséquence ici, car `mini.icons` fournit déjà les icônes.

Les parseurs suivent les révisions déclarées par la version verrouillée de nvim-treesitter. Ils ne sont pas reconstruits automatiquement à chaque lancement.

Un fichier `local.lua` dans ce dossier, ignoré par Git, peut adapter les réglages LSP à une machine. Il est chargé après les réglages partagés, avant activation des serveurs.

Depuis la racine du dépôt, après installation des plugins, vérifier le démarrage et les réglages :

```bash
nvim --headless "+luafile tests/smoke.lua"
```

Avec le parseur C installé, vérifier aussi le panneau des fonctions et les sauts :

```bash
nvim --headless "+luafile tests/outline.lua"
nvim --headless "+luafile tests/diagnostics.lua"
nvim -n -i NONE --headless "+luafile tests/messages.lua"
```

Ce contrôle ne remplace pas un test des serveurs dans un vrai projet, ni une validation native sous Windows.

## Confidentialité

Cette version est publiée avec un historique indépendant et une identité de commit générique. Aucun historique du dépôt source n'est importé. Le compte GitHub propriétaire du dépôt reste public : il ne s'agit pas d'une publication anonyme.

Garder les secrets et les réglages personnels hors du dépôt. `local.lua`, les fichiers `.env`, les clés, les licences et les fichiers générés courants sont ignorés par Git ; cela ne remplace pas une vérification avant chaque publication. Les téléchargements de plugins, d'outils et de parseurs contactent leurs éditeurs.
