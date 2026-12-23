// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

contract RefundFixed {
    mapping(address => uint256) public deposits;
    uint256 public totalDeposits;

    event Deposited(address indexed participant, uint256 amount);
    event Refunded(address indexed participant, uint256 amount);

    // Participants deposit ETH
    function deposit() external payable {
        require(msg.value > 0, "No ETH sent");

        deposits[msg.sender] += msg.value;
        totalDeposits += msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    // Each participant withdraws their own deposit
    function withdraw() external {
        uint256 amount = deposits[msg.sender];

        require(amount > 0, "No deposit");

        // Effects: update state before external interaction
        deposits[msg.sender] = 0;
        totalDeposits -= amount;

        emit Refunded(msg.sender, amount);

        // Interaction: transfer ETH to the caller
        (bool success,) = payable(msg.sender).call{value: amount}("");
        require(success, "Withdrawal failed");
    }
}
