// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0; // 指定编译器版本

contract SimpleOption {
    address public seller; // 期权卖方（锁入 5 ETH 赚取权利金）
    address public buyer;  // 期权买方（付 1 ETH 权利金以小博大）

    // 1. 卖方开仓：锁入 5 ETH 到合约池
    function createOption() public payable {
        require(msg.value == 5 ether, "Send 5 ETH");
        seller = msg.sender;
    }

    // 2. 买方买券：只付 1 ETH 权利金（当场打给卖方钱包）
    function buyOption() public payable {
        require(seller != address(0), "Create first");
        require(msg.value == 1 ether, "Pay 1 ETH");
        buyer = msg.sender;
        payable(seller).transfer(1 ether); // 卖方稳收 1 ETH 权利金
    }

    // 3. 到期结算：涨破 2000 U 买方提走 5 ETH；否则 5 ETH 原路退回卖方
    function settle(uint256 price) public {
        require(buyer != address(0), "Buy first");
        if (price > 2000) {
            // 大涨行权：买方提走池中 5 ETH
            payable(buyer).transfer(address(this).balance);
        } else {
            // 下跌弃权：5 ETH 退回卖方，买方只亏 1 ETH 定金
            payable(seller).transfer(address(this).balance);
        }
        seller = address(0); // 清空状态，方便接着测试暴跌行情
        buyer = address(0);
    }
}
