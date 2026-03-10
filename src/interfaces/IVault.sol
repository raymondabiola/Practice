// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IVault{
     function getTotalVaultValue() external returns(uint);
     function setTotalVaultValueToZero() external;
     function writeTotalVaultValue(uint _amount) external;
}