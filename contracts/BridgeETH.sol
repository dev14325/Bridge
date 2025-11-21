// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract BridgeETH {
    address private owner;
    modifier OnlyOwner() {
        require(msg.sender == owner, "Caller is not owner");
        _;
    }
    uint256 public balance;
    address public tokenAddress;

    event Deposit(address indexed depositor, uint amount); 

    mapping(address => uint256) public pendingBalance;

    constructor(address _tokenAddress) {
        owner = msg.sender;
        tokenAddress = _tokenAddress;
    }

    function deposit(IERC20 _tokenAddress, uint256 _amount) public {
        require(address(_tokenAddress) == tokenAddress);
        require(_tokenAddress.allowance(msg.sender, address(this)) >= _amount);
        require(_tokenAddress.transferFrom(msg.sender, address(this), _amount));
        emit Deposit(msg.sender, _amount);
    }

    function withdraw(IERC20 _tokenAddress, uint256 _amount) public {
        require(pendingBalance[msg.sender] >= _amount);
        pendingBalance[msg.sender] -= _amount;
        _tokenAddress.transfer(msg.sender, _amount);
    }

    function burnedOnOppositeChain(  // means someone burned WAnan token on other side Blockchain Communication
        address userAccount,
        uint256 _amount
    ) public OnlyOwner {
        pendingBalance[userAccount] += _amount;
    }
}
