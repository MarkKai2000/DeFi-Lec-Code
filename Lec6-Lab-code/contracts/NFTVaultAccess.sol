// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract NFTVaultAccess {
    address public owner;
    uint256 public totalMinted;         // 已铸造的 NFT 总数

    constructor() {
        owner = msg.sender;             // Account 3（NFT 项目方）部署合约
    }

    // 1. 正常用户铸造 NFT：支付 2 ETH 铸造 1 枚 NFT，资金存入合约金库
    function mintNFT() public payable {
        require(msg.value == 2 ether, "Need 2 ETH");
        totalMinted += 1;
    }

    // 2. 安全提款函数（正确示范）：严格校验调用者必须为 owner
    function safeWithdraw() public {
        require(msg.sender == owner, "Only owner");
        require(address(this).balance > 0, "Empty vault");
        payable(owner).transfer(address(this).balance);
    }

    // 3. 漏洞提款函数（复现 FlippazOne）：漏写 owner 权限校验，任何人都能盗空金库！
    function ownerWithdrawAll() public {
        require(address(this).balance > 0, "Empty vault");
        payable(msg.sender).transfer(address(this).balance);
    }
}
