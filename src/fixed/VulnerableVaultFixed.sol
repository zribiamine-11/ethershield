// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

contract VulnerableVaultFixed {
    mapping(address => uint256) public balances;

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() external {
        uint256 amount = balances[msg.sender];       // 1. Check : lire le solde
        require(amount > 0, "No balance to withdraw");

        balances[msg.sender] = 0;                     // 2. Effect : mettre à jour AVANT d'envoyer

        (bool success, ) = msg.sender.call{value: amount}(""); // 3. Interaction : envoyer en dernier
        require(success, "Transfer failed");
    }

    function vaultBalance() external view returns (uint256) {
        return address(this).balance;
    }
}