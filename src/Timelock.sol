// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TimeLock{

 uint256 public constant TIMELOCK_DURATION = 1 hours;

 function getTimeLockDuration() external pure returns(uint){
    return TIMELOCK_DURATION;
 }

}