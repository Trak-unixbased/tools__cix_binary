#!/bin/sh
if [ -e "/sys/class/scsi_host/host0/device/target0:0:0/0:0:0:0/block/" ]; then
	echo "udisk connect"
else
	echo "no udisk, usb test error"
	exit 1
fi

dir=~/usbtest
echo $dir
mkdir $dir
ret=0
dd if=/dev/random of=$dir/usbtmp bs=1M count=5
time=10
i=0
while  ! [ $time -eq 0 ]
do
rm $dir/ddout
dd if=$dir/usbtmp of=/dev/sda bs=1M seek=$i
dd if=/dev/sda of=$dir/ddout bs=1M skip=$i count=5
diff $dir/usbtmp $dir/ddout
ret=$?
echo $ret
if [ $ret -eq 0 ];
then
if [ $time -eq 1 ];
then
	echo "usb test pass"
fi
else
	echo "usb test error"
	exit $ret
fi
let time--
let i++
done
