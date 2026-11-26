// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0; // 指定编译器版本

contract SimpleFutures {
    address public longPlayer;  // 多头地址（赌涨）
    address public shortPlayer; // 空头地址（赌跌）

    // 1. 开多单：押入 1 ETH 保证金，赌价格涨（不低于 2000 U）
    function goLong() public payable {
        require(msg.value == 1 ether, "Send 1 ETH");
        longPlayer = msg.sender;
    }

    // 2. 开空单：押入 1 ETH 保证金，赌价格跌（低于 2000 U）
    function goShort() public payable {
        require(msg.value == 1 ether, "Send 1 ETH");
        shortPlayer = msg.sender;
    }

    // 3. 到期结算：涨了 2 ETH 全归多头，跌了 2 ETH 全归空头（输家爆仓）
    function settle(uint256 price) public {
        require(longPlayer != address(0), "No long");
        require(shortPlayer != address(0), "No short");
        if (price >= 2000) {
            // 涨：多头赢走池中全部 2 ETH
            payable(longPlayer).transfer(address(this).balance);
        } else {
            // 跌：空头赢走池中全部 2 ETH
            payable(shortPlayer).transfer(address(this).balance);
        }
        longPlayer = address(0); // 清空记录，方便再开下一局
        shortPlayer = address(0);
    }
}
