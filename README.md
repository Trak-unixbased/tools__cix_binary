# 🛠️ Outils Binaires et Tests CIX P1 (`tools__cix_binary`)

## 📖 Description du projet

Ce dépôt contient une collection d'outils binaires pré-compilés, d'images système et de scripts de test de validation fonctionnelle (*sanity checks*) destinés à la plateforme matérielle **CIX P1** fonctionnant sous un noyau **Linux 6.6**. 

Il est conçu pour valider le bon fonctionnement des périphériques bas niveau (GPU, NPU, VPU, USB, I2C, SPI, UART, MTD) sur différents environnements de déploiement :
- **Émulation** (`emu`) : Environnement de test via QEMU.
- **Carte d'évaluation** (`evb`) : Matériel physique de référence.
- **FPGA** (`fpga`) : Prototypage matériel.

> **Note** : Bien que GitHub détecte ce dépôt comme étant à 100% en "Shell" (en raison des scripts de test), il contient principalement des binaires ELF pré-compilés pour l'architecture cible de la plateforme CIX P1.

---

## 📂 Structure du projet

```text
.
├── device/
│   ├── fct_test/bench_files/       # Scripts de tests fonctionnels par environnement
│   │   ├── emu/                    # Tests pour l'émulation QEMU
│   │   ├── evb/                    # Tests pour la carte d'évaluation matérielle
│   │   └── fpga/                   # Tests pour l'implémentation FPGA
│   ├── images/                     # Images système pour le démarrage et les tests
│   │   ├── QEMU_EFI.fd             # Firmware UEFI pour QEMU
│   │   ├── cix-gpt                 # Image disque / table de partition
│   │   ├── mini_rootfs.cpio.gz     # Système de fichiers racine minimal
│   │   └── rootfs.cpio.gz          # Système de fichiers racine complet
│   └── misc/usr/share/cix/bin/     # Binaires utilitaires de diagnostic matériel
│       ├── i2cdetect, i2cget, i2cset, i2ctransfer, i3ctransfer # Outils bus I2C/I3C
│       ├── mtd_debug               # Outil de débogage mémoire flash (MTD)
│       ├── pmtool                  # Outil de gestion de l'alimentation
│       ├── spidev_fdx, spidev_test # Outils de test bus SPI



---

## 📂 Licence et Contribution

```text
### 🔍 Résumé de l'analyse effectuée pour rédiger ce README :
1. **Exploration de l'arborescence** : Identification des 3 piliers du dépôt (`fct_test`, `images`, `misc/usr/share/cix/bin`).
2. **Analyse du contenu** : Les fichiers `i2cdetect`, `spidev_test`, etc., sont des binaires ELF pré-compilés (taille de 14 Ko à 594 Ko), tandis que les fichiers `.sh` sont des scripts de validation fonctionnelle.
3. **Analyse des scripts** : L'examen de `gpu_sanity.sh` a révélé les dépendances exactes (`bash`, `awk`, `grep`, `insmod`) et les modules noyau attendus (`mali_kbase.ko`, `memory_group_manager.ko`), confirmant qu'il s'agit d'une plateforme embarquée avec un GPU ARM Mali.
4. **Contexte de la branche** : Le nom de la branche `cix_p1_k6.6_master` a été utilisé pour spécifier la version du noyau Linux (6.6) et le nom de la plateforme (CIX P1).
│       ├── uart_test               # Outil de test port série UART
│       └── vermagic                # Outil de vérification de version du noyau
