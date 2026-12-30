# Moto Android Auto Enabler (KernelSU / Magisk 模块)

面向摩托罗拉国行 MYUI（Android 13–16，实测 **moto g100 / XT2533-4 Android 16 + KernelSU 3.3.2**）的 **Android Auto 系统级特权启用模块**。

> **作者：Mario**  
> **模块 ID**：`moto_android_auto`  
> **当前版本**：`v1.0.0`  
> **适用环境**：已 Root（KernelSU / Magisk / APatch）且已开启 Google 基础服务（GMS + Google Play 商店）的国行设备

---

## 模块解决什么问题？

国行版 moto / MYUI 虽然自带 `GmsConfigOverlayCommon.apk`（已包含 `config_systemAutomotiveProjection = com.google.android.projection.gearhead`），但出厂移除了系统级 Android Auto 特权存根，并且缺少 Android 15/16 新增的车机投影特权权限。直接安装普通 Android Auto APK 会因缺少特权与 `SYSTEM_AUTOMOTIVE_PROJECTION` 角色导致**通信错误 22**、闪退或无法连接车机。

本模块通过系统无侵入方式一次性补齐全部依赖：
1. **Google 原签系统特权存根**：挂载 Google 官方原签名（SHA256 `FD:B0:0C:43:...EE:DF`）的 `AndroidAutoStubPrebuilt.apk` 至 `/product/priv-app`，Google Play 商店可直接无缝升级为完整最新版并永久保留 `PRIVILEGED` 特权身份。
2. **完整 Android 16 特权权限白名单**：内置 45 项 `privapp-permissions`（涵盖 `TOGGLE_AUTOMOTIVE_PROJECTION`、`REQUEST_COMPANION_PROFILE_AUTOMOTIVE_PROJECTION`、`CREATE_VIRTUAL_DEVICE`、`ADD_TRUSTED_DISPLAY`、`ADD_ALWAYS_UNLOCKED_DISPLAY`、`MANAGE_USB`、`BLUETOOTH_PRIVILEGED` 等），在 `ro.control_privapp_permissions=enforce` 下安全启动不卡米。
3. **后台与省电白名单**：通过 `androidauto-sysconfig.xml` 与开机脚本将 `com.google.android.projection.gearhead` 加入省电/流量保护/后台限制/定位节流豁免，防止行车中途被 Moto 安全中心或 Doze 杀掉。
4. **自动绑定车机投影角色**：开机后由 `service.sh` 自动确认主空间（User 0）的 `android.app.role.SYSTEM_AUTOMOTIVE_PROJECTION` 角色持有者为 `com.google.android.projection.gearhead`。
5. **原生适配 KernelSU 3.x（无 metamodule 也可用）**：针对 KernelSU 3.x 移除了内置 OverlayFS 挂载、且 Android 15/16 `/data` fscrypt 分区不能直接作 `lowerdir` 的限制，`post-fs-data.sh` 会自动检测环境——若未安装 `meta-overlayfs`，则通过只读 `tmpfs` + `overlayfs`（挂载源名 `KSU`，SELinux 标签 `u:object_r:system_file:s0`）完成精准挂载，完美兼容 `kernel_umount` 对普通/金融应用的隐藏。
6. **一键状态自检**：支持 KernelSU 管理器内点击模块「**运行（Action）**」查看挂载状态、包路径、角色绑定与最新日志。

---

## 安装与使用步骤

1. 若手机此前以普通用户应用方式安装过 Android Auto，**建议先卸载**（模块安装脚本也会自动检测并卸载用户版）。
2. 从 [Releases](../../releases) 下载最新的 **`MotoAndroidAuto-v1.0.0-ksu.zip`**。
3. 打开 **KernelSU 管理器 → 模块 → 从本地安装**，选择下载好的 ZIP 包刷入，完成后**重启手机**。
4. 重启后打开 **Google Play 商店** → 搜索 **Android Auto** → 点击「**更新**」（升级为完整最新版）。
5. 进入手机「**设置 → 已连接的设备 → 连接偏好设置 → Android Auto**」完成权限授权，连接车机数据线或蓝牙即可使用。

> **关于其他品牌国行手机**：同样已 Root 且启用 GMS 的 Android 13–16 国行设备也可参考使用；若为小米 HyperOS / OPPO ColorOS / vivo OriginOS 等 `GmsCnConfigOverlay` 移除了 `config_systemAutomotiveProjection` 的固件，需额外配合对应的 `AndroidAutoOverlay`（RRO）。未 Root 的国行手机无法刷入系统特权模块。

---

## 目录结构

```text
MotoAndroidAuto/
├── build_module.py                    # 模块打包脚本（自动统一 LF 换行与权限位）
└── module/
    ├── module.prop                    # 模块元数据
    ├── customize.sh                   # 安装脚本（自动清理冲突的用户版 Android Auto）
    ├── post-fs-data.sh                # KernelSU 3.x 兼容 tmpfs+OverlayFS 无侵入挂载脚本
    ├── service.sh                     # 开机绑定 SYSTEM_AUTOMOTIVE_PROJECTION 角色与 Doze 白名单
    ├── action.sh                      # KernelSU 管理器一键自检脚本
    ├── uninstall.sh                   # 卸载清理日志
    └── system/product/etc/
        ├── permissions/privapp-permissions-com.google.android.projection.gearhead.xml
        └── sysconfig/androidauto-sysconfig.xml
```

---

## 许可证

MIT License — Copyright (c) Mario
