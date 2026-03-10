// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IPause{
    function pause() external;
    function unpause() external;
    function getPausedState() external view returns(bool);
}