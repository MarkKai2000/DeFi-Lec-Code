// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ScamTokenTrap {
    address public owner;
    uint256 public victimTokens;        // 受害者持有的山寨代币数量
    bool public sellEnabled = false;    // 限售后门开关：默认禁止普通用户卖出（貔貅盘）

    constructor() {
        owner = msg.sender;             // Account 1（恶意项目方）部署合约
    }

    // 1. 受害者买币：用 ETH 换取山寨币（按 1 ETH = 1000 枚空气币计价）
    function buyToken() public payable {
        require(msg.value > 0, "Send ETH");
        victimTokens += (msg.value * 1000) / 1 ether;
    }

    // 2. 受害者尝试卖币离场：触发隐藏的限售后门（仅项目方可绕过或需开启开关）
    function sellToken() public {
        require(victimTokens > 0, "No tokens");
        require(sellEnabled || msg.sender == owner, "Sell disabled!");
        uint256 ethBack = (victimTokens * 1 ether) / 1000;
        victimTokens = 0;
        payable(msg.sender).transfer(ethBack);
    }

    // 3. 项目方撤池跑路（Rug Pull）：直接卷走池内全部真 ETH
    function rugPull() public {
        require(msg.sender == owner, "Only owner");
        require(address(this).balance > 0, "Empty pool");
        payable(owner).transfer(address(this).balance);
    }
}
