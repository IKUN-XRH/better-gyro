# 更好的陀螺仪（Better Gyro）· IKUN

把高通传感器 HAL 的 `libsns_direct_channel_stub.so` 替换为我们自己的 shim，让代码跑进传感器 HAL 进程；
再配合陀螺仪压枪参数（`debug.gyro.*` 系统属性）与常驻虚拟鼠标守护 `ikun_vmouse`。

## 文件

| 文件 | 说明 |
| --- | --- |
| `module.prop` | 模块信息 |
| `service.sh` | 开机等 8s → 读取 `/data/local/tmp/gyro_cfg.sh`（设置 debug.gyro.* 属性）→ 拉起 `ikun_vmouse` 守护 |
| `system/vendor/lib64/libsns_direct_channel_stub.so` | 我们的 shim（替换原库） |
| `system/vendor/lib64/libsns_direct_channel_stub.real` | 原库备份 |
| `tools/gyro_cfg.sh.example` | 陀螺仪参数示例 |

## 原理

- 原 `libsns_direct_channel_stub.so` 是空的桩实现；替换后可在 sensors HAL 进程里运行自定义代码（日志 tag：`gyroshim`）
- 参数通过系统属性下发（`/data/local/tmp/gyro_cfg.sh` 里 `setprop debug.gyro.*`）：

```sh
setprop debug.gyro.enable 1
setprop debug.gyro.cut 1
setprop debug.gyro.k 0.0250
setprop debug.gyro.axis_pitch 1
setprop debug.gyro.axis_yaw 0
setprop debug.gyro.sign_pitch 1
setprop debug.gyro.sign_yaw -1
setprop debug.gyro.pat "0 0"
```

- 还依赖 `/data/local/tmp/ikun_vmouse`（IKUN 虚拟鼠标守护，需手动放进去并 chmod 755）

## 安装 / 使用

1. KernelSU（或 Magisk）刷入模块 → 重启
2. 把 `ikun_vmouse` 放在 `/data/local/tmp/ikun_vmouse`（755）
3. （可选）把示例配置改成 `/data/local/tmp/gyro_cfg.sh`
4. 日志：`/data/local/tmp/gyro_boot.log`、`logcat -s gyroshim`

## 注意

- 该 shim 与特定机型 / ROM 的 vendor 传感器库绑定；只适用于对应机型与 ROM 版本，其它机型不要刷（不确定兼容性时请勿使用）
- 系统 OTA / 重新刷机可能覆盖 vendor，需要重刷模块
- shim 为二进制分发；如需从源码重编译，请参考仓库 issue

## License

MIT © 2026 IKUN