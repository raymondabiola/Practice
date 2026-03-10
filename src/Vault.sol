// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IPause} from "../src/interfaces/IPause.sol";

contract EvictionVault {

    IPause public pauseInt;

    mapping(address => uint256) public balances;


    uint256 public totalVaultValue;

    event Deposit(address indexed depositor, uint256 amount);
    event Withdrawal(address indexed withdrawer, uint256 amount);

    constructor(address _pause) payable {
    pauseInt = IPause(_pause);
    require(msg.value > 0, "Invalid Amount");
        totalVaultValue = msg.value;
    }

    receive() external payable {
        balances[tx.origin] += msg.value;
        totalVaultValue += msg.value;
        emit Deposit(tx.origin, msg.value);
    }

    function deposit() external payable {
        balances[msg.sender] += msg.value;
        totalVaultValue += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external {
        require(!pauseInt.getPausedState(), "transactions are paused");
        require(balances[msg.sender] >= amount);
        balances[msg.sender] -= amount;
        totalVaultValue -= amount;
        payable(msg.sender).transfer(amount);
        emit Withdrawal(msg.sender, amount);
    }

    function getTotalVaultValue() external view returns(uint){
        return totalVaultValue;
    }

    function setTotalVaultValueToZero() external{
        totalVaultValue = 0;
    }

    function writeTotalVaultValue(uint _amount) external {
        totalVaultValue -= _amount;
    }

}