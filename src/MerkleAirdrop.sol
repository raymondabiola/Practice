// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IPause} from "../src/interfaces/IPause.sol";
import {IVault} from "../src/interfaces/IVault.sol";
import "lib/openzeppelin-contracts/contracts/utils/cryptography/MerkleProof.sol";
    
    contract MerkleAirdrop{

    IPause public pauseInt;
    IVault public vaultInt;
     bytes32 public merkleRoot;
    mapping(bytes32 => bool) public usedHashes;
    mapping(address => bool) public claimed;

    event MerkleRootSet(bytes32 indexed newRoot);
    event Claim(address indexed claimant, uint256 amount);

    constructor(address _pause, address _vault){
        pauseInt = IPause(_pause);
        vaultInt = IVault(_vault);
    }
    function setMerkleRoot(bytes32 root) external {
        merkleRoot = root;
        emit MerkleRootSet(root);
    }

     function claim(bytes32[] calldata proof, uint256 amount) external {
        require(!pauseInt.getPausedState(), "Transactions are paused");
        bytes32 leaf = keccak256(abi.encodePacked(msg.sender, amount));
        bytes32 computed = MerkleProof.processProof(proof, leaf);
        require(computed == merkleRoot);
        require(!claimed[msg.sender]);
        claimed[msg.sender] = true;
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer Failed");
        vaultInt.writeTotalVaultValue(amount);
        emit Claim(msg.sender, amount);
    }
    }