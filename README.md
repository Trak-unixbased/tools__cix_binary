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
│       ├── uart_test               # Outil de test port série UART
│       └── vermagic                # Outil de vérification de version du noyau
