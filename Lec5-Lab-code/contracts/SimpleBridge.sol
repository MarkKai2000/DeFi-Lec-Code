// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SimpleBridge {
    address public relayer;      // 官方跨链中继器（部署者）
    uint256 public lockedETH;    // 源链 A 锁定的 ETH（单位：ETH 整数）
    uint256 public mintedWETH;   // 目标链 B 铸出的 wETH（单位：ETH 整数）
    bool public claimed;         // 防重放标记：该笔跨链是否已领取

    constructor() {
        relayer = msg.sender;
    }

    // 1. 源链 A：用户锁入 2 ETH 发起跨链
    function lockOnChainA() public payable {
        require(msg.value == 2 ether, "Send 2 ETH");
        lockedETH += 2;
        claimed = false; // 开启新一笔待确认跨链
    }

    // 2. 目标链 B：仅中继器可放行铸币，且同一笔跨链不可重放领取
    function mintOnChainB() public {
        require(msg.sender == relayer, "Only relayer");
        require(lockedETH >= 2 && !claimed, "Already claimed");
        claimed = true;
        mintedWETH += 2;
    }
}
