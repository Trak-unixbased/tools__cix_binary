# Exemple de commande QEMU (à adapter selon l'architecture exacte)
qemu-system-aarch64 \
  -M virt \
  -cpu cortex-a53 \
  -m 2048 \
  -bios device/images/QEMU_EFI.fd \
  -drive if=none,file=device/images/cix-gpt,format=raw,id=hd0 \
  -device virtio-blk-device,drive=hd0 \
  -initrd device/images/rootfs.cpio.gz \
  -append "console=ttyAMA0" \
  -nographic