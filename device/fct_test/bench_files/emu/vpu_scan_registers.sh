#!/bin/sh

printf "vpu power\n"
val=$(devmem 0x1423021c)
printf "0x1423021c: %s\n" $val

printf "mmsys_pll\n"
i=0
while [ $i -lt 4 ]
do
    addr=$((0x06572100 + i * 4))
    val=$(devmem $addr)
    printf "0x%x: %s\n" $addr $val
    i=$((i+1))
done

printf "vpu clock div\n"
val=$(devmem 0x06572114)
printf "0x06572114: %s\n" $val

printf "vpu clock gating\n"
val=$(devmem 0x0657211c)
printf "0x0657211c: %s\n" $val

printf "vpu hw reset\n"
val=$(devmem 0x16000400)
printf "0x16000400: %s\n" $val

printf "vpu_rcsu reset\n"
val=$(devmem 0x16000804)
printf "0x16000804: %s\n" $val

printf "vpu_rcsu strap_pin\n"
i=0
while [ $i -lt 3 ]
do
    addr=$((0x14230300 + i * 4))
    val=$(devmem $addr)
    printf "0x%x: %s\n" $addr $val
    i=$((i+1))
done

printf "mmhub mm_ni700 qchannel_function_enable\n"
val=$(devmem 0x0d030250)
printf "0x0d030250: %s\n" $val

printf "mmhub_pll\n"
i=0
while [ $i -lt 4 ]
do
    addr=$((0x06572000 + i * 4))
    val=$(devmem $addr)
    printf "0x%x: %s\n" $addr $val
    i=$((i+1))
done

printf "mmhub clk gating\n"
val=$(devmem 0x06572014)
printf "0x06572014: %s\n" $val

printf "mmhub_reset\n"
val=$(devmem 0x16000400)
printf "0x16000400: %s\n" $val

printf "mmhub_rcsu_reset\n"
val=$(devmem 0x16000800)
printf "0x16000800: %s\n" $val

printf "vpu register\n"
val=$(devmem 0x14240000)
printf "0x14240000: %s\n" $val
if [ "$val" = "0x56648002" ]; then
    printf "vpu register check pass\n"
else
    printf "vpu register check failed\n"
fi

printf "vpu main control registers\n"
i=0
while [ $i -lt 20 ]
do
    addr=$((0x14240000 + i * 4))
    val=$(devmem $addr)
    printf "0x%x: %s\n" $addr $val
    i=$((i+1))
done

printf "vpu LSID0 registers\n"
i=0
while [ $i -lt 15 ]
do
    addr=$((0x14240200 + i * 4))
    val=$(devmem $addr)
    printf "0x%x: %s\n" $addr $val
    i=$((i+1))
done

printf "vpu LSID1 registers\n"
i=0
while [ $i -lt 15 ]
do
    addr=$((0x14240240 + i * 4))
    val=$(devmem $addr)
    printf "0x%x: %s\n" $addr $val
    i=$((i+1))
done

printf "vpu LSID2 registers\n"
i=0
while [ $i -lt 15 ]
do
    addr=$((0x14240280 + i * 4))
    val=$(devmem $addr)
    printf "0x%x: %s\n" $addr $val
    i=$((i+1))
done

printf "vpu LSID3 registers\n"
i=0
while [ $i -lt 15 ]
do
    addr=$((0x142402c0 + i * 4))
    val=$(devmem $addr)
    printf "0x%x: %s\n" $addr $val
    i=$((i+1))
done

printf "mmhub AMNI config\n"
i=0
while [ $i -lt 27 ]
do
    addr=$((0x0d044000 + i * 0x1000 + 0x48))
    val=$(devmem $addr)
    if [ $i -eq 24 ]; then
        printf "0x%x: %s  rcsu\n" $addr $val
    elif [ $i -eq 25 ]; then
        printf "0x%x: %s  vpu_slv0\n" $addr $val
    elif [ $i -eq 26 ]; then
        printf "0x%x: %s  vpu_slv1\n" $addr $val
    else
        printf "0x%x: %s\n" $addr $val
    fi
    i=$((i+1))
done
