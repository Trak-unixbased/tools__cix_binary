#!/bin/sh

aipu_module=$(find /lib/modules/ -name "aipu.ko")
if [ -n "$aipu_module" ]; then
    insmod "$aipu_module"
else
    echo "Error: aipu.ko not found"
    exit 1
fi


export LD_LIBRARY_PATH=/usr/share/cix/lib:$LD_LIBRARY_PATH

cd /usr/share/cix/testdata/npu/scripts

./run.sh -a X2_1204MP3 -d ./../../../bin/ -t aipu_profiler_test -c tflite_alexnet_3core
