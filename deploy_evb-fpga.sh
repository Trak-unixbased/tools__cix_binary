# 1. Copier les binaires utilitaires
sudo cp -r device/misc/usr/share/cix/bin/* /usr/share/cix/bin/
sudo chmod +x /usr/share/cix/bin/*

# 2. Copier les scripts de test correspondant à votre environnement (ex: evb)
sudo mkdir -p /usr/share/cix/fct_test/
sudo cp -r device/fct_test/bench_files/evb/* /usr/share/cix/fct_test/
sudo chmod +x /usr/share/cix/fct_test/*.sh