// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test} from "forge-std/Test.sol";
import {VulnerableAccessControl} from "../src/vulnerable/AccessControl.sol";
import {AccessControlFixed} from "../src/fixed/AccessControlFixed.sol";
import {AttackerAccessControl} from "./AttackerAccessControl.sol";

contract AccessControlTest is Test {
    VulnerableAccessControl vulnerable;
    AccessControlFixed fixedContract;

    AttackerAccessControl attackerVulnerable;
    AttackerAccessControl attackerFixed;

    address owner;
    address attacker;

    function setUp() public {
        owner = makeAddr("owner");
        attacker = makeAddr("attacker");

        // Deploy vulnerable contract
        vm.prank(owner);
        vulnerable = new VulnerableAccessControl();

        // Deploy fixed contract
        vm.prank(owner);
        fixedContract = new AccessControlFixed();

        // Deploy attacker contracts
        attackerVulnerable = new AttackerAccessControl(address(vulnerable));
        attackerFixed = new AttackerAccessControl(address(fixedContract));
    }

    // TEST 1: Vulnerable contract allows ownership takeover
    function testVulnerableOwnershipTakeover() public {
        vm.prank(attacker);
        attackerVulnerable.attackSetOwner();

        assertEq(vulnerable.owner(), address(attackerVulnerable));
    }

    // TEST 2: Fixed contract blocks ownership takeover
    function testFixedBlocksOwnershipTakeover() public {
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Not owner"));
        vm.prank(attacker);
        attackerFixed.attackSetOwner();

        assertEq(fixedContract.owner(), owner);
    }

    // TEST 3: Anyone can pause vulnerable contract
    function testVulnerableUnauthorizedPause() public {
        vm.prank(attacker);
        attackerVulnerable.attackPause();

        assertTrue(vulnerable.paused());
    }

    // TEST 4: Fixed contract blocks unauthorized pause
    function testFixedBlocksUnauthorizedPause() public {
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Not owner"));
        vm.prank(attacker);
        attackerFixed.attackPause();

        assertFalse(fixedContract.paused());
    }

    // TEST 5: Anyone can drain vulnerable contract
    function testVulnerableUnauthorizedWithdrawal() public {
        vm.deal(address(vulnerable), 5 ether);

        vm.prank(attacker);
        attackerVulnerable.attackWithdrawAll();

        assertEq(address(vulnerable).balance, 0);
        assertEq(address(attackerVulnerable).balance, 5 ether);
    }

    // TEST 6: Fixed contract blocks unauthorized withdrawal
    function testFixedBlocksUnauthorizedWithdrawal() public {
        vm.deal(address(fixedContract), 5 ether);

        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Not owner"));
        vm.prank(attacker);
        attackerFixed.attackWithdrawAll();

        assertEq(address(fixedContract).balance, 5 ether);
        assertEq(address(attackerFixed).balance, 0);
    }
}
