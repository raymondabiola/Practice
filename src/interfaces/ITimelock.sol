// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface ITimelock {
    function getTimeLockDuration() external view returns(uint);
}