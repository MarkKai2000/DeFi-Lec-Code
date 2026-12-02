# DeFi-Lec-Code（当前实验：Lec5 稳定币、预言机与跨链桥）

**DeFi 实验五：稳定币、预言机与跨链桥智能合约交互实验配套源码与实验要求**

本仓库按实验课次分文件夹存放历次《DeFi 安全》课程的 Solidity 实验源码，**根目录 `README.md` 始终展示当前最新一次实验（Lec5）的实验要求**。全程可在浏览器内置的 [Remix IDE](https://remix.ethereum.org)（`Remix VM` 本地模拟环境，Solidity `^0.8.0`）中编译、部署与交互体验，无需安装钱包插件或连接真实公链。

---

## 本次实验目录（`Lec5-Lab-code/`）

```text
DeFi-Lec-Code/
├── README.md                          # 当前实验要求（Lec5）
├── Lec5-Lab-code/                     # 【本次实验】稳定币、预言机与跨链桥
│   ├── README.md
│   └── contracts/
│       ├── SimpleStablecoin.sol       # 实验一：超额抵押稳定币铸造、150% 风控与销毁赎回
│       ├── SimpleOracle.sol           # 实验二：AMM 浅池预言机操纵攻击与 TWAP 防御
│       └── SimpleBridge.sol           # 实验三：跨链桥“锁定—铸造”与越权/重放防御
└── Lec4-Lab-code/                     # 【往期实验】借贷、清算与衍生品
    ├── README.md
    └── contracts/
        ├── SimpleLending.sol
        ├── SimpleFutures.sol
        └── SimpleOption.sol
```

---

## 本次实验要求（Lec5）

### 1. 实验提交要求（保存以下 3 张 Remix 截图，无需写报告）

每张截图均须同时包含**顶部 `Account` 钱包余额**与**左侧展开的合约交互面板**：

1. **截图 1（稳定币销毁赎回验证）**：`Account 1` 在 `SimpleStablecoin` 中存入 `1 ETH` 铸造 `1000 sUSD`、测试 `mintMore()` 触发 `"Need 150% collateral"` 拦截后，调用 `burn()` 销毁稳定币赎回抵押品。截出 **`Account 1` 余额恢复约 `99.999 ETH`** 且 **`sUSD` 查询为 `0`**。
2. **截图 2（预言机操纵强平验证）**：`Account 2` 抵押 `1 ETH` 借出 `1000 U`；攻击者 `Account 3` 调用 `dumpETH()` 砸入 `10 ETH` 将现货预言机 `spotPrice` 压低至 `500`；测试 `safeLiquidate()` 被 `"Price manipulated!"` 拦截后，调用漏洞版 `liquidate()` 抢走 `1 ETH`。截出 **`Account 3` 余额升至约 `90.999 ETH`**，且 **`debt = 0`**、**`spotPrice = 500`**。
3. **截图 3（跨链桥防重放拦截验证）**：`Account 4`（官方中继器）部署 `SimpleBridge`，`Account 5` 在源链调用 `lockOnChainA()` 锁入 `2 ETH`；测试 `Account 6` 越权铸币被 `"Only relayer"` 拦截后，切回 `Account 4` 调用 `mintOnChainB()` 铸出 `2 wETH`，再点击一次 `mintOnChainB()` 触发防重放拦截。截出 **`lockedETH = 2`**、**`mintedWETH = 2`**、**`claimed = true`**，且终端输出红色报错 **`"Already claimed"`**。

---

### 2. 角色账户分配表（全程无需复制粘贴地址）

| 实验模块 | 合约文件 | 参与账户 | 核心操作 |
| :--- | :--- | :--- | :--- |
| **实验一：超额抵押稳定币** | `SimpleStablecoin.sol` | `Account 1` | `mint()`（`1 ether`）→ `mintMore()`（`revert`）→ `burn()` |
| **实验二：预言机操纵与防御** | `SimpleOracle.sol` | `Account 2` / `Account 3` | `Account 2` `borrow()`（`1 ether`）→ `Account 3` `dumpETH()`（`10 ether`）→ `safeLiquidate()`（`revert`）→ `liquidate()` |
| **实验三：跨链桥与防重放** | `SimpleBridge.sol` | `Account 4` / `5` / `6` | `Account 4` 部署 → `Account 5` `lockOnChainA()`（`2 ether`）→ `Account 6` 越权拦截 → `Account 4` 铸币并测试重放拦截 |

---

### 3. 快速上手（Remix VM）

1. 打开 [https://remix.ethereum.org](https://remix.ethereum.org)（自动跳转至 `app.remix.live`）。
2. 在左侧 **`Files`** 面板 `contracts` 目录下分别新建 `SimpleStablecoin.sol`、`SimpleOracle.sol`、`SimpleBridge.sol`，粘贴 `Lec5-Lab-code/contracts/` 下对应源码。
3. 点击 **`Compile`**（选择 `0.8.x` 编译器）完成编译。
4. 点击 **`Deploy`**，确认 `Environment` 为 **`Remix VM`**，按上表切换 `Account 1` ～ `Account 6` 完成部署与交互。
   > **防报错提示**：调用红色 `payable` 按钮前需将 `Value` 填好数值并将单位从 `wei` 改为 `ether`；调用完后若下一步要点击橙色普通交易按钮，**务必先将 `Value` 改回 `0`**！
