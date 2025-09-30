#!/bin/sh

echo "Check VPU related power/clock/reset status"
source ./vpu_scan_registers.sh

cur_dir=$(pwd)
lsmod_vpu=$(lsmod|grep amvx)
if [ -n "$lsmod_vpu" ]
then
    echo "VPU driver has been installed, rmmod for re-inistall"
    rmmod amvx
fi

exist_video_node=$(ls /dev/video* | wc -l)

echo "Installing VPU driver"
insmod ${cur_dir}/dependency/bin/amvx.ko hw_core_mask=1 disable_dfs=1
decode_node="/dev/video$((exist_video_node))"
encode_node="/dev/video$((exist_video_node + 1))"

echo "decode_node: $decode_node"
echo "encode_node: $encode_node"

if [ ! -e $decode_node ]
then
    echo "Error: not find video decode device $decode_node"
    exit -1
fi
if [ ! -e $encode_node ]
then
    echo "Error: not find video encode device $encode_node"
    exit -1
fi

mount -t debugfs none /sys/kernel/debug
mkdir /lib/firmware
cp -fp ${cur_dir}/dependency/firmware/* /lib/firmware/
export PATH=${cur_dir}/dependency/bin:$PATH
export LD_LIBRARY_PATH=${cur_dir}/dependency/lib:$LD_LIBRARY_PATH
chmod 777 dependency/bin/*

echo 3 > /sys/kernel/debug/amvx/log/group/session/severity
echo 3 > /sys/kernel/debug/amvx/log/group/generic/severity
echo 3 > /sys/kernel/debug/amvx/log/group/dev/severity
echo 3 > /sys/kernel/debug/amvx/log/group/firmware_interface/severity

echo ram0 > /sys/kernel/debug/amvx/log/group/session/drain
echo ram0 > /sys/kernel/debug/amvx/log/group/generic/drain
echo ram0 > /sys/kernel/debug/amvx/log/group/dev/drain
echo ram0 > /sys/kernel/debug/amvx/log/group/firmware_interface/drain

# run VPU FCT case for single core check
input_yuv="${cur_dir}/hevc_encode/nv12_1920x1080_f3.yuv"
golden_file="${cur_dir}/hevc_encode/golden/mve_hevc_1920x1080_MP_L6_bidi_gop3_b1_cqp35_1core.hevc"
if [ ! -f $golden_file ]
then
    echo "Error: not find golden file $golden_file"
    exit -1
fi

core_index=0
available_core=0
while [ $core_index -le 3 ]
do
    # set core
    mask=$((1<<core_index))
    echo "mask value: $mask"
    echo ${mask} > /sys/module/amvx/parameters/hw_core_mask
    echo "Encode test for single core id: ${core_index}"
    encode_file="${cur_dir}/hevc_encode/mvx_hevc_1920x1080_MP_L6_bidi_gop3_b1_cqp35_core${core_index}.hevc"
    log_file="${cur_dir}/hevc_encode/mvx_hevc_1920x1080_MP_L6_bidi_gop3_b1_cqp35_core${core_index}.log"

    # driver log save
    driver_log_file="${cur_dir}/hevc_encode/mvx_hevc_1920x1080_MP_L6_bidi_gop3_b1_cqp35_core${core_index}_driver.log"

    echo "mvx_encoder --dev ${encode_node} -f raw -o hevc -i yuv420_nv12 -w 1920 -h 1080 --fps 30 --profile 0 --level 10 --frames 3 --gop 1 --gopsize 3 --bframes 1 --fixedqp 35 ${input_yuv} ${encode_file}"

    # for fpga debug
    if [ $core_index -gt 0 ]
    then
        echo "Skip test mask: $mask"
    else
        mvx_logd -C
        mvx_logd --follow > ${driver_log_file} &

        mvx_encoder --dev ${encode_node} -f raw -o hevc -i yuv420_nv12 -w 1920 -h 1080 --fps 30 --profile 0 --level 10 --frames 3 --gop 1 --gopsize 3 --bframes 1 --fixedqp 35 ${input_yuv} ${encode_file}

        killall -9 mvx_logd
        # cat ${driver_log_file}
        diff $encode_file $golden_file > /dev/null
    fi
    if [ $? != 0 ]
    then
        echo "FAIL: FCT result is different from golden on core: ${core_index}"
    else
        echo "PASS: FCT result is the same with golden on core: ${core_index}"
        available_core=$((available_core | mask))
    fi
    core_index=$((core_index + 1))
done

echo "Finished VPU FCT test, available_core mask = $available_core"

rmmod amvx
