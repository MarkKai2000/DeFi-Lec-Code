// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SimpleStablecoin {
    uint256 public ethPrice = 2000; // ETH 当前价格（2000 U）
    uint256 public sUSD;            // 当前铸出的稳定币总量（单位：U）

    // 1. 存入 1 ETH 抵押品，按 200% 抵押率铸造 1000 sUSD
    function mint() public payable {
        require(msg.value == 1 ether, "Send 1 ETH");
        sUSD += 1000;
    }

    // 2. 尝试再多铸 1000 sUSD（总计 2000 sUSD，抵押率跌破 150% 红线，被风控拦截）
    function mintMore() public {
        uint256 collateralValue = (address(this).balance / 1 ether) * ethPrice;
        require((sUSD + 1000) * 150 <= collateralValue * 100, "Need 150% collateral");
        sUSD += 1000;
    }

    // 3. 销毁 1000 sUSD 稳定币，赎回抵押的 1 ETH
    function burn() public {
        require(sUSD >= 1000, "No sUSD to burn");
        sUSD -= 1000;
        payable(msg.sender).transfer(1 ether);
    }
}
