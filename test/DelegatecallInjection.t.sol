// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test} from "forge-std/Test.sol";
import {DelegatecallInjection} from "../src/vulnerable/DelegatecallInjection.sol";
import {DelegatecallInjectionFixed} from "../src/fixed/DelegatecallInjectionFixed.sol";
import {AttackerDelegatecall} from "./AttackerDelegatecall.sol";

contract DelegatecallInjectionTest is Test {
    DelegatecallInjection vulnerable;
    DelegatecallInjectionFixed fixedContract;

    AttackerDelegatecall attacker;
    AttackerDelegatecall fixedAttacker;

    address owner;
    address attackerEOA;

    function setUp() public {
        owner = makeAddr("owner");
        attackerEOA = makeAddr("attacker");

        vm.prank(owner);
        vulnerable = new DelegatecallInjection();

        vm.prank(owner);
        fixedContract = new DelegatecallInjectionFixed();

        attacker = new AttackerDelegatecall(address(vulnerable));
        fixedAttacker = new AttackerDelegatecall(address(fixedContract));
    }

    // Attack succeeds against vulnerable contract
    function testVulnerableDelegatecallOverwritesStorage() public {
        attacker.attack();

        assertEq(vulnerable.owner(), address(attacker));
        assertEq(vulnerable.value(), 1337);
    }

    // Old delegatecall attack fails against fixed contract
    function testFixedBlocksDelegatecallAttack() public {
        vm.expectRevert();
        fixedAttacker.attack();

        assertEq(fixedContract.owner(), owner);
        assertEq(fixedContract.value(), 0);
    }

    // Only owner can update the value
    function testFixedBlocksUnauthorizedValueUpdate() public {
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Not owner"));
        vm.prank(attackerEOA);
        fixedContract.setValue(1337);

        assertEq(fixedContract.value(), 0);
    }

    // Owner can legitimately update the value
    function testFixedAllowsOwnerToUpdateValue() public {
        vm.prank(owner);
        fixedContract.setValue(42);

        assertEq(fixedContract.value(), 42);
    }

    // Only owner can transfer ownership
    function testFixedBlocksUnauthorizedOwnershipTransfer() public {
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Not owner"));
        vm.prank(attackerEOA);
        fixedContract.transferOwnership(attackerEOA);

        assertEq(fixedContract.owner(), owner);
    }
}
