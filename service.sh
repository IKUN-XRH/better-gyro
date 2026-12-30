#!/system/bin/sh
# service.sh —— 开机应用持久化配置
MODDIR=${0%/*}
LOG=/data/local/tmp/gyro_boot.log

{
echo "=== boot $(date) ==="

# 等系统属性服务就绪
sleep 8

# 1. 应用陀螺仪压枪配置
if [ -f /data/local/tmp/gyro_cfg.sh ]; then
    . /data/local/tmp/gyro_cfg.sh
    echo "  已应用 /data/local/tmp/gyro_cfg.sh"
else
    echo "  无配置文件，使用 shim 内置默认值"
fi

# 2. 启动常驻虚拟鼠标守护
if [ -x /data/local/tmp/ikun_vmouse ]; then
    if ! pidof ikun_vmouse >/dev/null 2>&1; then
        setsid /data/local/tmp/ikun_vmouse > /data/local/tmp/_vm.log 2>&1 < /dev/null &
        sleep 2
        echo "  vmouse started pid=$(pidof ikun_vmouse)"
    else
        echo "  vmouse 已在运行 pid=$(pidof ikun_vmouse)"
    fi
else
    echo "  !! ikun_vmouse 缺失"
fi

echo "  cut=$(getprop debug.gyro.cut) k=$(getprop debug.gyro.k) pitch=$(getprop debug.gyro.sign_pitch) yaw=$(getprop debug.gyro.sign_yaw)"
} >> "$LOG" 2>&1
