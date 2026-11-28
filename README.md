# dm1q-rom — Evolution X 11.x (Android 16) 编排仓库 · 国行 Galaxy S23 (SM-S911x)

> **一句话**：在 LineageOS 基础上编译 Evolution X，适配国行 S23，目标是 **中国移动 / 中国联通 5G（VoLTE）**。
> 本仓库只是**编排中心**（manifest + 脚本），编译发生在你接入的 x86 机器上（ServerHive / 腾讯云竞价 / CNB / 自托管 runner）。

## 现状速览（2026-11-28 核实）

| 项 | 状态 |
|---|---|
| ROM | Evolution X **11.x = Android 16**（LOS 23.2 base，bka 分支） |
| ⚠️ EvoX A17 | **cnb 分支今天刚初始化为 EvoX 12.x (A17/LOS 24.0)**，但 dm1q 设备树还没搬——等官方移植后再升 |
| 设备树 | Evolution-X-Devices 全套自有（dm1q + sm8550-common + kernel + vendor×2），**bka 分支 2026-08 初始化，含 PhhIms** |
| lunch 目标 | `lineage_dm1q`（EvoX 沿用 LOS 命名） |
| GMS | **EvoX 自带**（`WITH_GMS=true` 默认），要 vanilla 就 `export WITH_GMS=false` |
| 签名 | 自编 = **Unofficial**（EvoX 官方构建强制走自家 Jenkins，自编 zip 不能对外标 Official） |
| 国行 S9110 | EvoX XDA 首帖白名单含 SM-S9110 ✅（LOS 官方只收 S911B，这正是自编的动机） |

## 中国联通 / 移动 5G（VoLTE）真话表

| 项 | 状态 |
|---|---|
| IMS 技术底座 | ✅ sm8550-common（bka 分支）已引入 **PhhIms**（2026-06-20），LOS 侧同期也有 Generic IMS |
| 移动 CarrierSettings | ✅ 有覆盖（carrierid 1435） |
| 电信 CarrierSettings | ✅ 有覆盖（2237） |
| **联通 CarrierSettings** | ⚠️ **空配置**（`46001.xml` = `<carrier_config/>`），IMS 注册走 AOSP 默认——**必须真机实测** |
| 欧洲实证 | LOS 24.0 nightly 20261029 双卡 VoLTE + VoWiFi 双通（XDA 帖 4764065） |

### 编译成功后必做（VoLTE 验证三步）

1. 插卡拨电话；拨 `*#*#4636#*#*` → 手机信息 → 看 **IMS 注册状态**
2. **铁证判据**：4G 能通话 / 5G 只能上网 = IMS 没注册
3. 联通若失败 → 从移动的 carrier_config 克隆改 MCC/MNC（46001→46006/46001）加进设备树重编——这一步是设备树改动，我可以帮忙做

## 编译三步（任何 x86_64 Linux，400G 盘 + 64G RAM 起步）

```bash
# 1. 同步（EvoX bka manifest + dm1q 五件套，partial clone）
curl -sL https://raw.githubusercontent.com/justincnn/dm1q-rom/main/scripts/sync.sh | bash -s -- ~/evox-dm1q

# 2. 编译（默认带 GMS；vanilla: export WITH_GMS=false 再跑）
cd ~/evox-dm1q && bash /path/to/build.sh   # 或 curl build.sh | bash

# 3. 产物
out/target/product/dm1q/EvolutionX-11.x-*.zip
```

## 后端对照（资源到了就用哪个）

| 后端 | 成本 | 一次全量 | 入口 |
|---|---|---|---|
| ServerHive | 按租期计（bot 问价） | **~30 分钟**（96 核裸金属） | TG `@ServerHive_bot` `/ask` |
| 腾讯云竞价 16 核 | ¥2-4/次 | 3-4h | 开机后 curl 本仓库脚本 |
| CNB（已就绪） | 免费 160 核时/月 | 需拆分（4h 上限） | `justincnn/dm1q-build`（守望重试中） |
| 自托管 runner | 机器自备 | 随机器 | 装 runner 后跑 `.github/workflows/build-selfhost.yml` |

## 目录说明

- `manifests/evox-cnb.xml` — 主 manifest（名字保留 cnb 但**内容 = bka/A16 五件套**；分支命名跟随 EvoX 官方树的分支名）
- `scripts/sync.sh` / `build.sh` — 见上，接受 `WORKDIR` 参数，不依赖特定后端
- `local-manifest` 分支 — `evox-cnb.xml` 的直链版，`repo init` 时 curl 用
