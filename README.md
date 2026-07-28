# GhostLock for OPPO Find X8 (pkb110)

适配设备：OPPO Find X8（PKB110，MT6991 / Dimensity 9400），  
内核版本：`6.6.118-android15-8-gebdfad32d749-ab15099304-4k`，ColorOS 16（16.0.9.400）。

本仓库是 [YuKongA/ghostlock-phk10](https://github.com/YuKongA/ghostlock-phk10) 的副本，
仅做了 PKB110 设备适配（`src/devices/pkb110/offsets.h` + MT6991 的
`kernel_phys_load=0x80000000`，并去掉了上游硬编码的 PHK110 banner 校验，
改为按 offsets 表匹配），利用与 SELinux 收尾流程与上游完全一致。
同时保留上游 Find N5（PHK110）设备条目，按 uname 自动匹配。

**实机验证（2026-07-29，Find X8 / PKB110）**：越狱成功，SELinux 恢复 Enforcing 后
**网络正常**，无需手动 setenforce 0。与上游一致，通常需要**连续执行两次**后状态完全
稳定（第一次完成后若没网，再跑一到两遍即可）。

## 构建

```powershell
make ghostlock
```

产物为项目根目录的 `ghostlock`。

## 安装与运行

### 前置条件

本仓库不内嵌 `ksud` 也不包含 KernelSU 软件。运行前请确保设备上已有 ksud，脚本按以下顺序查找：

1. `/data/app/*/me.weishu.kernelsu*/lib/arm64/libksud.so`
2. `/data/local/tmp/ksud`
3. `/data/adb/ksu/bin/ksud`

如果三个路径都不存在，W1/W2 仍可能完成 uid 0 提权，但 KernelSU 不会加载。

```powershell
.\install.ps1
adb shell /data/local/tmp/ghostlock
```

脚本会执行 W1（SELinux）和 W2（cred），然后使用 `ksud late-load --allow-shell`，完成 KernelSU 越狱，并重新加载 SELinux policy、恢复 Enforcing、执行 `su -c 'rmmod oplus_secure_guard_new'`。

恢复 Enforcing 后如果网络不可用，请关闭并重新打开一次 Wi-Fi 或移动数据。如果依旧没网，再执行一次脚本一般可以解决。

## 说明

- Root 和 KernelSU 状态不持久，重启后需要重新运行。
- 仅在已获授权的自有设备上进行安全研究。
