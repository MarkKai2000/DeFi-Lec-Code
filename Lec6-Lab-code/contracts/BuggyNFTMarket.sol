// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract BuggyNFTMarket {
    address public nftOwner;            // 当前 NFT 所有者
    address public refundPayee;         // 有权提取货款的收款人（模拟 pendingWithdrawals 记账对象）
    uint256 public pendingETH;          // 待提取的货款金额（单位：Wei）
    bool public forSale = true;         // 挂单状态：默认以 3 ETH 挂单出售

    constructor() {
        nftOwner = msg.sender;          // Account 6（原卖家）拥有 NFT 并挂单出售
    }

    // 1. 存在状态覆写漏洞的购买函数（复现 CryptoPunk V1）
    function buggyBuyNFT() public payable {
        require(forSale, "Not for sale");
        require(msg.value == 3 ether, "Price is 3 ETH");

        // 【致命漏洞】第一步先改写了 nftOwner 并下架，导致原卖家地址丢失！
        nftOwner = msg.sender;
        forSale = false;

        // 【漏洞触发】第二步将货款记给“当前的 nftOwner”，实际记到了买家自己名下！
        refundPayee = nftOwner;
        pendingETH += msg.value;
    }

    // 2. 提取货款函数：只有被记账的 refundPayee 才能提走合约里的 3 ETH
    function withdraw() public {
        require(msg.sender == refundPayee, "Not payee");
        uint256 amount = pendingETH;
        require(amount > 0, "Nothing to withdraw");
        pendingETH = 0;
        payable(msg.sender).transfer(amount);
    }
}
