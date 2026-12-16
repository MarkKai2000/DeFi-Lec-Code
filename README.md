# DeFi-Lec-Code（当前实验：Lec7 DeFi 聚合器安全攻防）

**DeFi 实验七：DeFi 聚合器安全攻防交互实验配套源码与实验要求**

本仓库按实验课次分文件夹存放历次《DeFi 安全》课程的 Solidity 实验源码，**根目录 `README.md` 始终展示当前最新一次实验（Lec7）的实验要求**。全程可在浏览器内置的 [Remix IDE](https://remix.ethereum.org)（`Remix VM` 本地模拟环境，Solidity `^0.8.0`）中编译、部署与交互体验，无需安装钱包插件或连接真实公链。

---

## 本次实验目录（`Lec7-Lab-code/`）

```text
DeFi-Lec-Code/
├── README.md                          # 当前实验要求（Lec7）
├── Lec7-Lab-code/                     # 【本次实验】DeFi 聚合器安全攻防
│   ├── README.md
│   ├── Lec7-聚合器安全攻防实验任务书.pdf
│   └── contracts/
│       ├── FakeDepositVault.sol       # 实验一：虚假充值漏洞（Pickle / GrowthDeFi）
│       └── UninitAggregator.sol       # 实验二：未初始化合约权限泄漏（Furucombo / ValueDeFi）
├── Lec6-Lab-code/                     # 【往期实验】Token 与 NFT 智能合约安全攻防
│   ├── README.md
│   ├── Lec6-Token与NFT智能合约安全实验任务书.pdf
│   └── contracts/
│       ├── ScamTokenTrap.sol
│       └── NFTVaultAccess.sol
├── Lec5-Lab-code/                     # 【往期实验】稳定币、预言机与跨链桥
│   ├── README.md
│   └── contracts/
│       ├── SimpleStablecoin.sol
│       ├── SimpleOracle.sol
│       └── SimpleBridge.sol
└── Lec4-Lab-code/                     # 【往期实验】借贷、清算与衍生品
    ├── README.md
    └── contracts/
        ├── SimpleLending.sol
        ├── SimpleFutures.sol
        └── SimpleOption.sol
```

---

## 本次实验要求（Lec7）

### 1. 实验提交要求（保存以下 2 张 Remix 截图，无需写报告）

每张截图均须同时包含**顶部 `Account` 钱包余额**、**左侧展开的合约交互面板**与**底部终端绿色成功日志**：

1. **截图 1（虚假充值漏洞盗库验证）**：`Account 1`（正常用户）部署 `FakeDepositVault` 并转入 `2 ETH` 调用 `depositETH()`；攻击者 `Account 2` 调用 `depositFakeToken(2)` 零成本白嫖凭证额度，随后调用 `withdraw()` 盗走金库 `2 ETH`。截出 **`Account 2` 余额升至约 `101.999 ETH`**、合约 **`Balance = 0 ETH`** 且 **`vaultETH = 0`**。
2. **截图 2（未初始化合约权限泄漏盗库验证）**：`Account 3`（项目方）部署 `UninitAggregator` 但漏调初始化，`Account 4`（用户）转入 `2 ETH` 调用 `deposit()`；黑客 `Account 5` 调用 `adminWithdraw()` 被 `"Only owner"` 拦截后，抢先调用 `initialize()` 接管 `owner` 权限，再调用 `adminWithdraw()` 盗走全部 `2 ETH`。截出 **`Account 5` 余额升至约 `101.999 ETH`**、合约 **`Balance = 0 ETH`** 且 **`totalFunds = 0`**。

---

### 2. 角色账户分配表（全程无需复制粘贴地址）

| 实验模块 | 合约文件 | 参与账户 | 核心操作 |
| :--- | :--- | :--- | :--- |
| **实验一：虚假充值漏洞** | `FakeDepositVault.sol` | `Account 1` / `Account 2` | `Account 1` 部署并 `depositETH()`（`2 ether`）→ `Account 2` `depositFakeToken(2)` → `withdraw()` |
| **实验二：未初始化权限泄漏** | `UninitAggregator.sol` | `Account 3` / `4` / `5` | `Account 3` 部署 → `Account 4` `deposit()`（`2 ether`）→ `Account 5` `adminWithdraw()`（`revert`）→ `initialize()` → `adminWithdraw()` |

---

### 3. 快速上手（Remix VM）

1. 打开 [https://remix.ethereum.org](https://remix.ethereum.org)（自动跳转至 `app.remix.live`）。
2. 在左侧 **`Files`** 面板 `contracts` 目录下分别新建 `FakeDepositVault.sol`、`UninitAggregator.sol`，粘贴 `Lec7-Lab-code/contracts/` 下对应源码。
3. 点击 **`Compile`**（选择 `0.8.x` 编译器）完成编译。
4. 点击 **`Deploy`**，确认 `Environment` 为 **`Remix VM`**，按上表切换 `Account 1` ～ `Account 5` 完成部署与交互。
   > **防报错提示**：调用红色 `payable` 按钮前需将 `Value` 填好数值并将单位从 `wei` 改为 `ether`；调用完后若下一步要点击橙色普通交易按钮，**务必先将 `Value` 改回 `0`**！
