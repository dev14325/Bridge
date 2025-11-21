 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

interface IBUSDT is IERC20 {
    function mint(address _to, uint256 _amount) external;
    function burn(address _from, uint256 _amount) external;
}


contract BridgeETH {
     address private owner; 
        modifier OnlyOwner() {
        require(msg.sender == owner, "Caller is not owner");
        _;
    }

    uint256 balances;
    address public tokenAddress;
    event Burn(address indexed burner , uint amount);
    mapping(address=>uint256) pendingBalance;

    

    constructor(address _tokenAddress)  {
        owner = msg.sender;
        tokenAddress = _tokenAddress;

    }

    function withdraw(IBUSDT _tokenAddress, uint256 _amount) public {
           require(pendingBalance[msg.sender] >= _amount);
        pendingBalance[msg.sender] -= _amount;
        _tokenAddress.mint(msg.sender, _amount);

        
    }

    function burn(IBUSDT _tokenAddress , uint _amount) public{
        require(address(_tokenAddress) == tokenAddress);
        _tokenAddress.burn(msg.sender,_amount);
        emit Burn(msg.sender,_amount);
        
    }

    function depositHappendOtherSide(address userAccount , uint _amount) public OnlyOwner {
      pendingBalance[userAccount] +=_amount;



    }
}