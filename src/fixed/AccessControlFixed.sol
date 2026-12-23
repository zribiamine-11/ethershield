// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

contract AccessControlFixed {
    address public owner;
    bool public paused;

    bool private locked;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event PauseUpdated(bool paused);

    // Restrict access to the owner
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    // Prevent operations when the contract is paused
    modifier whenNotPaused() {
        require(!paused, "Contract is paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        emit OwnershipTransferred(address(0), msg.sender);
    }

    // Only the owner can transfer ownership
    function setOwner(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Invalid owner");

        address previousOwner = owner;
        owner = newOwner;

        emit OwnershipTransferred(previousOwner, newOwner);
    }

    // Only the owner can pause or unpause the contract
    function setPaused(bool _paused) external onlyOwner {
        paused = _paused;
        emit PauseUpdated(_paused);
    }

    // Only the owner can withdraw funds
    function withdrawAll() external onlyOwner whenNotPaused {
        require(!locked, "Reentrant call");
        locked = true;

        uint256 amount = address(this).balance;
        require(amount > 0, "No funds");

        (bool success,) = payable(owner).call{value: amount}("");
        require(success, "Transfer failed");

        locked = false;
    }

    // Accept ETH only when the contract is not paused
    receive() external payable whenNotPaused {}
}
