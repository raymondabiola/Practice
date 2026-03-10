// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IPause} from "../src/interfaces/IPause.sol";
import {ITimelock} from "../src/interfaces/ITimelock.sol";
import {AccessControl} from "lib/openzeppelin-contracts/contracts/access/AccessControl.sol";


contract MultiSig is AccessControl{

    bytes32 public constant OWNERS_ROLE = keccak256("OWNERS_ROLE");

    IPause public pauseInt;
    ITimelock public timelockInt;

    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 confirmations;
        uint256 submissionTime;
        uint256 executionTime;
    }

    address[] public owners;
    mapping(address => bool) public isOwner;

     uint256 public threshold;

    mapping(uint256 => Transaction) public transactions;

    uint256 public txCount;
     mapping(uint256 => mapping(address => bool)) public confirmed;

      event Submission(uint256 indexed txId);
    event Confirmation(uint256 indexed txId, address indexed owner);
    event Execution(uint256 indexed txId);

    constructor(address _pause, address _timelockAddr, address[] memory _owners, uint256 _threshold){
        pauseInt = IPause(_pause);
        timelockInt = ITimelock(_timelockAddr);
        require(_owners.length > 0, "no owners");
        threshold = _threshold;

        for (uint i = 0; i < _owners.length; i++) {
            address o = _owners[i];
            require(o != address(0));
            _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
            _grantRole(OWNERS_ROLE, o);
        }
    }

    function getOwnerRole() public pure returns(bytes32){
        return OWNERS_ROLE;
    }

     function submitTransaction(address to, uint256 value, bytes calldata data) external {
        require(!pauseInt.getPausedState(), "transactions are paused");
        require(isOwner[msg.sender]);
        uint256 id = txCount++;
        transactions[id] = Transaction({
            to: to,
            value: value,
            data: data,
            executed: false,
            confirmations: 1,
            submissionTime: block.timestamp,
            executionTime: 0
        });
        confirmed[id][msg.sender] = true;
        emit Submission(id);
    }

    function confirmTransaction(uint256 txId) external {
        require(!pauseInt.getPausedState(), "transactions are paused");
        require(isOwner[msg.sender]);
        Transaction storage txn = transactions[txId];
        require(!txn.executed);
        require(!confirmed[txId][msg.sender]);
        confirmed[txId][msg.sender] = true;
        txn.confirmations++;
        if (txn.confirmations == threshold) {
            txn.executionTime = block.timestamp + timelockInt.getTimeLockDuration();
        }
        emit Confirmation(txId, msg.sender);
    }

    function executeTransaction(uint256 txId) external {
        Transaction storage txn = transactions[txId];
        require(txn.confirmations >= threshold);
        require(!txn.executed);
        require(block.timestamp >= txn.executionTime);
        txn.executed = true;
        (bool s,) = txn.to.call{value: txn.value}(txn.data);
        require(s);
        emit Execution(txId);
    }
}