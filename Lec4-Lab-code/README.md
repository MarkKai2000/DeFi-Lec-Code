# Lec4-Lab-code

**DeFi 实验四：借贷、清算与衍生品智能合约交互实验配套源码**

本仓库包含《DeFi 实验：借贷、清算与衍生品合约交互》的全部 Solidity 实验合约代码，全程可在浏览器内置的 [Remix IDE](https://remix.ethereum.org)（`Remix VM` 本地模拟环境，Solidity `^0.8.0`）中编译、部署与交互体验，无需安装钱包插件或连接真实公链。

---

## 目录结构

```text
Lec4-Lab-code/
├── README.md
└── contracts/
    ├── SimpleLending.sol   # 实验一 & 实验二：超额抵押借贷与暴跌清算合约
    ├── SimpleFutures.sol   # 实验三：多空保证金对赌期货合约
    └── SimpleOption.sol    # 实验四：看涨期权（以小博大、亏损封顶）合约
```

---

## 实验合约说明

| 序号 | 合约文件 | 合约名称 | 核心机制与实验角色分配 |
| :--- | :--- | :--- | :--- |
| 实验一 & 二 | `contracts/SimpleLending.sol` | `SimpleLending` | **超额抵押借贷与强平清算**：`Account 1` 存入 `1 ETH`（初始价 `2000 U`），最高可借 `1000 U`（50% 抵押借款上限）；当 `ethPrice` 跌破 `1200 U` 清算红线时，`Account 2` 调用 `liquidate()` 清零债务并领走 `1 ETH` 抵押品。 |
| 实验三 | `contracts/SimpleFutures.sol` | `SimpleFutures` | **多空对赌期货**：`Account 3`（多头 `goLong`）与 `Account 4`（空头 `goShort`）各押入 `1 ETH` 保证金对赌结算价是否不低于 `2000 U`；到期赢家通吃池中 `2 ETH`，输家保证金爆仓归零。 |
| 实验四 | `contracts/SimpleOption.sol` | `SimpleOption` | **欧式看涨期权（Call Option）**：卖方（`Account 5` / `Account 7`）锁入 `5 ETH` 标的资产，买方（`Account 6` / `Account 8`）仅支付 `1 ETH` 权利金；若结算价 `> 2000 U` 买方行权提走 `5 ETH`（净赚 `4 ETH`），若下跌买方弃权最多仅亏 `1 ETH` 权利金，绝不爆仓。 |

---

## 快速上手（Remix VM）

1. 打开 [https://remix.ethereum.org](https://remix.ethereum.org)（自动跳转至 `app.remix.live`）。
2. 在左侧 **`Files`** 面板的 `contracts` 目录下分别新建 `SimpleLending.sol`、`SimpleFutures.sol`、`SimpleOption.sol`，粘贴对应源码。
3. 点击 **`Compile`**（选择 `0.8.x` 编译器）完成编译。
4. 点击 **`Deploy`**，确认 `Environment` 为 **`Remix VM`**，按实验任务书指引切换 `Account 1` ～ `Account 8` 完成部署与交互。
   > **防报错提示**：调用红色 `payable` 按钮前需将 `Value` 填好数值并将单位从 `wei` 改为 `ether`；调用完后若下一步要点击橙色普通交易按钮，**务必先将 `Value` 改回 `0`**！
