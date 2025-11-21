// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockUSDT is ERC20 {
    address private owner;

    modifier OnlyOwner() {
        require(msg.sender == owner, "Caller is not owner");
        _;
    }

    constructor() ERC20("Anan", "Anan") {
        owner = msg.sender;
    }

    function mint(address to, uint256 amount) public OnlyOwner {
        _mint(to, amount);
    }
}
