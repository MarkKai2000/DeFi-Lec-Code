// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SimpleOracle {
    uint256 public poolETH = 10;       // 迷你资金池 ETH 数量
    uint256 public poolUSDT = 20000;   // 迷你资金池 USDT 数量
    uint256 public spotPrice = 2000;   // 现货预言机价格（初始 2000 U）
    uint256 public twapPrice = 2000;   // 安全参考价（如 Chainlink / TWAP）
    uint256 public debt;               // 借款人欠款（单位：U）

    // 1. 借款人存入 1 ETH 抵押，借出 1000 U
    function borrow() public payable {
        require(msg.value == 1 ether, "Send 1 ETH");
        debt += 1000;
    }

    // 2. 攻击者向浅池砸入 10 ETH，按 x*y=k 压低现货预言机价格
    function dumpETH() public payable {
        require(msg.value == 10 ether, "Send 10 ETH");
        uint256 k = poolETH * poolUSDT; // 10 * 20000 = 200000
        poolETH += 10;                  // 变为 20 ETH
        poolUSDT = k / poolETH;         // 变为 10000 USDT
        spotPrice = poolUSDT / poolETH; // 10000 / 20 = 500 U（暴跌！）
    }

    // 3. 安全清算（防御）：校验现货价不得偏离参考价超 20%，拦截预言机操纵
    function safeLiquidate() public {
        require(spotPrice >= twapPrice * 80 / 100, "Price manipulated!");
        require(debt > 0 && spotPrice < 1200, "Still safe");
        debt = 0;
        payable(msg.sender).transfer(1 ether);
    }

    // 4. 脆弱的清算：盲信现货预言机，跌破 1200 U 即强平抢走 1 ETH
    function liquidate() public {
        require(debt > 0 && spotPrice < 1200, "Still safe");
        debt = 0;
        payable(msg.sender).transfer(1 ether);
    }
}
