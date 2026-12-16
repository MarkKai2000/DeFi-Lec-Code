// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FakeDepositVault {
    uint256 public vaultETH;     // 金库真实 ETH 记账（单位：ETH 整数）
    uint256 public userCredit;   // 当前获得的聚合器凭证额度

    // 1. 正常用户：存入真 ETH 获得等额凭证
    function depositETH() public payable {
        require(msg.value == 2 ether, "Send 2 ETH");
        vaultETH += 2;
        userCredit += 2;
    }

    // 2. 虚假充值漏洞（复现 GrowthDeFi / Pickle）：未校验代币合法性，盲信传入的假币数量
    function depositFakeToken(uint256 fakeAmount) public {
        require(fakeAmount > 0, "Amount > 0");
        userCredit += fakeAmount;
    }

    // 3. 凭凭证提款：直接按 userCredit 提走金库里的真 ETH
    function withdraw() public {
        require(userCredit >= 2 && address(this).balance >= 2 ether, "Insufficient balance");
        userCredit -= 2;
        vaultETH -= 2;
        payable(msg.sender).transfer(2 ether);
    }
}
