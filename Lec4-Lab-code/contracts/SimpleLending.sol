// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0; // 指定编译器版本

contract SimpleLending {
    uint256 public ethPrice = 2000; // ETH 当前价格（初始 2000 U）
    uint256 public debt;            // 当前借出的欠款（单位：U）

    // 【实验一】1. 存入 1 ETH 当抵押品
    function deposit() public payable {
        require(msg.value == 1 ether, "Send 1 ETH");
    }

    // 【实验一】2. 借钱：存 1 ETH（值 2000 U）最多只准借 1000 U
    function borrow(uint256 amount) public {
        require(address(this).balance >= 1 ether, "Deposit first");
        require(debt + amount <= 1000, "Max 1000 U");
        debt += amount;
    }

    // 【实验二】3. 改价格：模拟市场暴跌
    function setPrice(uint256 newPrice) public {
        ethPrice = newPrice;
    }

    // 【实验二】4. 一键清算：ETH 跌破 1200 U 红线时，任何人可领走 1 ETH
    function liquidate() public {
        require(debt > 0 && ethPrice < 1200, "Still safe");
        debt = 0; // 欠款一笔勾销，抵押的 1 ETH 奖励给清算人
        payable(msg.sender).transfer(address(this).balance);
    }
}
