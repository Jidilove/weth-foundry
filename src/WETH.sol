// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";

contract WETH is ERC20 {
    mapping(address => uint256) private reserves;

    constructor() ERC20("Wrapped Ether", "WETH") {}

    function mint() public payable {
        require(msg.value > 0, "Zero ETH sent");

        reserves[msg.sender] += msg.value;
        _mint(msg.sender, msg.value);
    }

    function burn(uint256 amount) external {
        require(amount > 0, "Zero amount");
        require(balanceOf(msg.sender) >= amount, "Insufficient token balance");
        require(reserves[msg.sender] >= amount, "Insufficient reserve");

        _burn(msg.sender, amount);
        reserves[msg.sender] -= amount;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "ETH transfer failed");
    }

    function getReserve(address user) external view returns (uint256) {
        return reserves[user];
    }

    receive() external payable {
        mint();
    }
}