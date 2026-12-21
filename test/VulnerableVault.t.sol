
// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test} from "forge-std/Test.sol";

import {VulnerableVault} from "../src/vulnerable/VulnerableVault.sol";
import {VulnerableVaultFixed} from "../src/fixed/VulnerableVaultFixed.sol";
import {AttackerVulnerableVault} from "./AttackerVulnerableVault.sol";

contract VulnerableVaultTest is Test {

    address victim = makeAddr("victim");

    // ==========================================
    // TEST 1: EXPLOIT THE VULNERABLE VAULT
    // ==========================================

    function test_Reentrancy_ExploitsVulnerableVault() public {

        // 1. Deploy vulnerable contract
        VulnerableVault vault = new VulnerableVault();

        // 2. Victim deposits 5 ETH
        vm.deal(victim, 5 ether);

        vm.prank(victim);
        vault.deposit{value: 5 ether}();

        assertEq(vault.vaultBalance(), 5 ether);

        // 3. Deploy attacker
        AttackerVulnerableVault attacker =
            new AttackerVulnerableVault(address(vault));

        // 4. Give attacker 1 ETH
        vm.deal(address(this), 1 ether);

        // 5. Execute attack
        attacker.attack{value: 1 ether}();

        // 6. Verify results
        assertEq(vault.vaultBalance(), 0 ether);
        assertEq(attacker.attackerBalance(), 6 ether);

        // Victim's recorded balance still says 5 ETH
        assertEq(vault.balances(victim), 5 ether);

        // Attacker's recorded balance is reset to zero
        assertEq(vault.balances(address(attacker)), 0);

    }

    // ==========================================
    // TEST 2: FIXED VAULT BLOCKS THE ATTACK
    // ==========================================

    function test_Reentrancy_FixedVaultBlocksAttack() public {

        // 1. Deploy fixed contract
        VulnerableVaultFixed vault = new VulnerableVaultFixed();

        // 2. Victim deposits 5 ETH
        vm.deal(victim, 5 ether);

        vm.prank(victim);
        vault.deposit{value: 5 ether}();

        assertEq(vault.vaultBalance(), 5 ether);

        // 3. Deploy the SAME attacker
        AttackerVulnerableVault attacker =
            new AttackerVulnerableVault(address(vault));

        // 4. Give attacker 1 ETH
        vm.deal(address(this), 1 ether);

        // 5. Attack must revert
        vm.expectRevert(
            abi.encodeWithSignature(
                "Error(string)",
                "Transfer failed"
            )
        );

        attacker.attack{value: 1 ether}();

        // 6. Verify that victim's funds are protected
        assertEq(vault.vaultBalance(), 5 ether);

        // Victim still owns the recorded 5 ETH
        assertEq(vault.balances(victim), 5 ether);

        // Attacker received nothing
        assertEq(attacker.attackerBalance(), 0);

        // Attacker's deposit was reverted too
        assertEq(vault.balances(address(attacker)), 0);

    }
}
