#!/bin/bash

if [ -e "/dev/mali0" ]; then
    echo "gpu driver already insmod"
else
    memory_group_module=$(find /lib/modules/ -name "memory_group_manager.ko")
    if [ -n "$memory_group_module" ]; then
        insmod "$memory_group_module"
    else
        echo "Error: memory_group_manager.ko not found"
        exit 1
    fi

    mali_kbase_module=$(find /lib/modules/ -name "mali_kbase.ko")
    if [ -n "$mali_kbase_module" ]; then
        insmod "$mali_kbase_module" fw_debug=1 disable_dvfs=1 disable_protected_memory=1
    else
        echo "Error: mali_kbase.ko not found"
        exit 1
    fi

    if [ -e "/dev/mali0" ]; then
        echo "gpu driver insmod success"
    else
        echo "Error: gpu driver insmod failed"
        exit 1
    fi
fi

LD_LIBRARY_PATH_OLD="$LD_LIBRARY_PATH"
if [ -e "/usr/share/cix/gpu_dummy/lib" ]; then
    export LD_LIBRARY_PATH="/usr/share/cix/gpu_dummy/lib/"
else
    echo "Error: /usr/share/cix/gpu_dummy/lib not found"
    exit 1
fi

test_core=1
available_core=0

if [ -e "/sys/class/misc/mali0/device/core_mask" ]; then
    available_core_mask=$(printf "%d" $(cat /sys/class/misc/mali0/device/core_mask | awk 'NR==4{print}' | awk '{print $5}'))
    printf "current available core mask: 0x%x\n" $available_core_mask
    for ((i=0; i<12; i++))
    do
        if (( ($test_core & $available_core_mask) != 0 )); then
            printf "set core_mask = 0x%x\n" $test_core
            printf -v core '%x' "$test_core"
            echo $core > /sys/class/misc/mali0/device/core_mask
            debug_info=$(cat /sys/class/misc/mali0/device/core_mask | awk 'NR==1{print}')
            echo $debug_info
            debug_core=$(echo $debug_info | awk '{print $6}')

            if [ "$(printf "%d" $debug_core)" = "$test_core" ]; then
                if [ -e "/usr/share/cix/gpu_dummy/bin/mali_gles_integration_suite" ]; then
                    /usr/share/cix/gpu_dummy/bin/mali_gles_integration_suite --suite="gles1_api_integration" --test="Triangles" --testid=1 > temp.txt
                    sleep 0.1
                    if grep -q "All 1 tests passed" temp.txt; then
                        available_core=$(($available_core | $test_core))
                        printf "core_mask = 0x%x test success\n" $test_core
                    else
                        printf "core_mask = 0x%x test failed\n" $test_core
                    fi
                    rm temp.txt
                else
                    echo "Error: mali_gles_integration_suite file not found"
                    exit 1
                fi
            else
                printf "Error: set core_mask:0x%x not equal with current debug core mask:0x%x" $test_core $debug_core
                exit 1
            fi
        fi
        test_core=$((test_core << 2))
    done
else
    echo "Error: /sys/class/misc/mali0/device/core_mask file not found"
    exit 1
fi

export LD_LIBRARY_PATH="$LD_LIBRARY_PATH_OLD"
printf "GPU available shader core: 0x%x\n" $available_core

if [ $available_core -g 0 ];then
	echo "gpu sanity test pass"
else
	echo "gpu sanity test fail"
fi
