// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IMultiSig} from "../src/interfaces/IMultiSig.sol";
import {IVault} from "../src/interfaces/IVault.sol";


contract Pause{

    IMultiSig public multiSig;
    IVault public vaultInt;

    bool public paused;

    constructor(address _multiSig, address _vault){
        multiSig = IMultiSig(_multiSig);
        vaultInt = IVault(_vault);
    }

    function pause() external {
        require(multiSig.hasRole(multiSig.getOwnerRole(), msg.sender), "Not Owner");
        paused = true;
    }

    function unpause() external {
        require(multiSig.hasRole(multiSig.getOwnerRole(), msg.sender), "Not Owner");
        paused = false;
    }

    function getPausedState() external view returns(bool){
         return paused;
    }

        function emergencyWithdrawAll() external {
        payable(msg.sender).transfer(address(this).balance);
        vaultInt.setTotalVaultValueToZero();
    }
}