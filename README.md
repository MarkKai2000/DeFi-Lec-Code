# DeFi-Lec-Code（当前实验：Lec6 Token 与 NFT 智能合约安全攻防）

**DeFi 实验六：Token 与 NFT 智能合约安全攻防交互实验配套源码与实验要求**

本仓库按实验课次分文件夹存放历次《DeFi 安全》课程的 Solidity 实验源码，**根目录 `README.md` 始终展示当前最新一次实验（Lec6）的实验要求**。全程可在浏览器内置的 [Remix IDE](https://remix.ethereum.org)（`Remix VM` 本地模拟环境，Solidity `^0.8.0`）中编译、部署与交互体验，无需安装钱包插件或连接真实公链。

---

## 本次实验目录（`Lec6-Lab-code/`）

```text
DeFi-Lec-Code/
├── README.md                          # 当前实验要求（Lec6）
├── Lec6-Lab-code/                     # 【本次实验】Token 与 NFT 智能合约安全攻防
│   ├── README.md
│   ├── Lec6-Token与NFT智能合约安全实验任务书.pdf
│   └── contracts/
│       ├── ScamTokenTrap.sol          # 实验一：ERC-20 貔貅盘限售后门与撤池跑路（VIPSwap / DWAP）
│       ├── NFTVaultAccess.sol         # 实验二：NFT 合约权限校验缺失导致金库被盗（FlippazOne）
│       └── BuggyNFTMarket.sol         # 实验三：NFT 交易市场状态覆写“零元购”漏洞（CryptoPunk V1）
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

## 本次实验要求（Lec6）

### 1. 实验提交要求（保存以下 3 张 Remix 截图，无需写报告）

每张截图均须同时包含**顶部 `Account` 钱包余额**、**左侧展开的合约交互面板**与**底部终端绿色成功日志**：

1. **截图 1（ERC-20 貔貅盘与撤池跑路验证）**：`Account 1`（恶意项目方）部署 `ScamTokenTrap`，`Account 2`（受害者）转入 `2 ETH` 调用 `buyToken()` 买入 `2000` 枚山寨币，再尝试 `sellToken()` 触发 `"Sell disabled!"` 限售后门拦截；随后切回 `Account 1` 调用 `rugPull()` 卷走池内全部 `2 ETH`。截出 **`Account 1` 余额升至约 `101.999 ETH`**、合约 **`Balance = 0 ETH`** 且 **`victimTokens = 2000`**。
2. **截图 2（NFT 合约访问控制缺失盗库验证）**：`Account 3`（NFT 项目方）部署 `NFTVaultAccess`，`Account 4` 支付 `2 ETH` 调用 `mintNFT()` 铸造 1 枚 NFT；外部黑客 `Account 5` 调用安全版 `safeWithdraw()` 被 `"Only owner"` 拦截后，改调漏写权限校验的 `ownerWithdrawAll()` 盗走金库 `2 ETH`。截出 **`Account 5` 余额升至约 `101.999 ETH`**、合约 **`Balance = 0 ETH`** 且 **`totalMinted = 1`**。
3. **截图 3（NFT 市场状态覆写“零元购”验证）**：`Account 6`（原卖家）部署 `BuggyNFTMarket` 挂单出售 NFT；攻击买家 `Account 7` 支付 `3 ETH` 调用 `buggyBuyNFT()` 触发状态覆写，使 `nftOwner` 与 `refundPayee` 同时变为 `Account 7`；原卖家 `Account 6` 调用 `withdraw()` 报错 `"Not payee"` 后，切回 `Account 7` 调用 `withdraw()` 全额提回 `3 ETH`。截出 **`Account 7` 余额回到约 `99.999 ETH`**、合约 **`Balance = 0 ETH`**、**`pendingETH = 0`**、**`forSale = false`** 且 **`nftOwner` 仍为 `Account 7`**。

---

### 2. 角色账户分配表（全程无需复制粘贴地址）

| 实验模块 | 合约文件 | 参与账户 | 核心操作 |
| :--- | :--- | :--- | :--- |
| **实验一：貔貅盘与撤池跑路** | `ScamTokenTrap.sol` | `Account 1` / `Account 2` | `Account 1` 部署 → `Account 2` `buyToken()`（`2 ether`）→ `sellToken()`（`revert`）→ `Account 1` `rugPull()` |
| **实验二：NFT 权限校验缺失** | `NFTVaultAccess.sol` | `Account 3` / `4` / `5` | `Account 3` 部署 → `Account 4` `mintNFT()`（`2 ether`）→ `Account 5` `safeWithdraw()`（`revert`）→ `ownerWithdrawAll()` |
| **实验三：NFT 状态覆写零元购** | `BuggyNFTMarket.sol` | `Account 6` / `Account 7` | `Account 6` 部署 → `Account 7` `buggyBuyNFT()`（`3 ether`）→ `Account 6` `withdraw()`（`revert`）→ `Account 7` `withdraw()` |

---

### 3. 快速上手（Remix VM）

1. 打开 [https://remix.ethereum.org](https://remix.ethereum.org)（自动跳转至 `app.remix.live`）。
2. 在左侧 **`Files`** 面板 `contracts` 目录下分别新建 `ScamTokenTrap.sol`、`NFTVaultAccess.sol`、`BuggyNFTMarket.sol`，粘贴 `Lec6-Lab-code/contracts/` 下对应源码。
3. 点击 **`Compile`**（选择 `0.8.x` 编译器）完成编译。
4. 点击 **`Deploy`**，确认 `Environment` 为 **`Remix VM`**，按上表切换 `Account 1` ～ `Account 7` 完成部署与交互。
   > **防报错提示**：调用红色 `payable` 按钮前需将 `Value` 填好数值并将单位从 `wei` 改为 `ether`；调用完后若下一步要点击橙色普通交易按钮，**务必先将 `Value` 改回 `0`**！
