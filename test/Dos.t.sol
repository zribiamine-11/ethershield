// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test} from "forge-std/Test.sol";
import {VulnerableRefund} from "../src/vulnerable/Dos.sol";
import {RefundFixed} from "../src/fixed/DosFixed.sol";
import {AttackerDos} from "./AttackerDos.sol";

contract DosTest is Test {
    VulnerableRefund vulnerable;
    RefundFixed fixedContract;

    AttackerDos attackerVulnerable;
    AttackerDos attackerFixed;

    address alice;

    function setUp() public {
        vulnerable = new VulnerableRefund();
        fixedContract = new RefundFixed();

        attackerVulnerable = new AttackerDos(address(vulnerable));
        attackerFixed = new AttackerDos(address(fixedContract));

        alice = makeAddr("alice");
    }

    // Vulnerable contract: attacker blocks all refunds
    function testVulnerableDoSBlocksAllRefunds() public {
        vm.deal(alice, 1 ether);

        vm.prank(alice);
        vulnerable.deposit{value: 1 ether}();

        attackerVulnerable.attack{value: 1 ether}();

        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Refund failed"));
        vulnerable.refundAll();

        assertEq(address(vulnerable).balance, 2 ether);
        assertEq(vulnerable.deposits(alice), 1 ether);
        assertEq(vulnerable.deposits(address(attackerVulnerable)), 1 ether);
    }

    // Fixed contract: Alice can withdraw despite the malicious participant
    function testFixedAllowsAliceToWithdraw() public {
        vm.deal(alice, 1 ether);

        vm.prank(alice);
        fixedContract.deposit{value: 1 ether}();

        attackerFixed.attack{value: 1 ether}();

        vm.prank(alice);
        fixedContract.withdraw();

        assertEq(alice.balance, 1 ether);
        assertEq(fixedContract.deposits(alice), 0);
        assertEq(address(fixedContract).balance, 1 ether);
    }

    // Fixed contract: attacker cannot block other users
    function testFixedAttackerCannotBlockOtherWithdrawals() public {
        vm.deal(alice, 1 ether);

        vm.prank(alice);
        fixedContract.deposit{value: 1 ether}();

        attackerFixed.attack{value: 1 ether}();

        // Attacker's own withdrawal fails
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Withdrawal failed"));
        attackerFixed.attackWithdraw();

        // Alice can still withdraw independently
        vm.prank(alice);
        fixedContract.withdraw();

        assertEq(alice.balance, 1 ether);
        assertEq(address(fixedContract).balance, 1 ether);
        assertEq(fixedContract.deposits(alice), 0);
        assertEq(fixedContract.deposits(address(attackerFixed)), 1 ether);
    }
}
