// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract UninitAggregator {
    address public owner;        // 管理员地址（未初始化前为 0x000...000）
    bool public initialized;     // 初始化标记
    uint256 public totalFunds;   // 聚合器锁仓资金（单位：ETH 整数）

    // 1. 初始化函数（复现 Furucombo 漏调/未锁死初始化漏洞）：任何人都能抢先接管 owner！
    function initialize() public {
        require(!initialized, "Already initialized");
        owner = msg.sender;
        initialized = true;
    }

    // 2. 正常用户：存入 2 ETH 参与聚合器理财
    function deposit() public payable {
        require(msg.value == 2 ether, "Send 2 ETH");
        totalFunds += 2;
    }

    // 3. 管理员提款函数：虽然校验了 owner，但因合约未初始化，任何人抢先 initialize() 即可盗空！
    function adminWithdraw() public {
        require(msg.sender == owner, "Only owner");
        require(address(this).balance > 0, "Empty vault");
        totalFunds = 0;
        payable(owner).transfer(address(this).balance);
    }
}
