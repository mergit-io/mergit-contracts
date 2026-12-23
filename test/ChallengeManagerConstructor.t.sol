// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {Identity} from "../src/Identity.sol";
import {ReceiptRegistry} from "../src/ReceiptRegistry.sol";
import {Escrow} from "../src/Escrow.sol";
import {StakeVault} from "../src/StakeVault.sol";
import {ChallengeManager} from "../src/ChallengeManager.sol";
import {ReputationAnchor} from "../src/ReputationAnchor.sol";
import {IChallengeManager} from "../src/interfaces/IChallengeManager.sol";
import {MockUSDC} from "./mocks/MockUSDC.sol";

contract ChallengeManagerConstructorTest is Test {
    MockUSDC usdc;
    Identity id;
    ReceiptRegistry reg;
    Escrow escrow;
    StakeVault vault;
    ReputationAnchor anchor;
    address reserve = makeAddr("reserve");

    function setUp() public {
        usdc = new MockUSDC();
        id = new Identity();
        reg = new ReceiptRegistry(id);
        escrow = new Escrow(usdc, id, 600);
        vault = new StakeVault(usdc, 5);
        anchor = new ReputationAnchor();
    }

    function test_constructorAcceptsNonZeroAddresses() public {
        ChallengeManager cm = new ChallengeManager(usdc, escrow, reg, vault, anchor, reserve);
        assertEq(address(cm.usdc()), address(usdc));
        assertEq(address(cm.escrow()), address(escrow));
        assertEq(address(cm.registry()), address(reg));
        assertEq(address(cm.vault()), address(vault));
        assertEq(address(cm.anchor()), address(anchor));
        assertEq(cm.reserve(), reserve);
    }

    function test_constructorRejectsZeroUsdc() public {
        vm.expectRevert(IChallengeManager.ZeroAddress.selector);
        new ChallengeManager(MockUSDC(address(0)), escrow, reg, vault, anchor, reserve);
    }

    function test_constructorRejectsZeroEscrow() public {
        vm.expectRevert(IChallengeManager.ZeroAddress.selector);
        new ChallengeManager(usdc, Escrow(address(0)), reg, vault, anchor, reserve);
    }

    function test_constructorRejectsZeroRegistry() public {
        vm.expectRevert(IChallengeManager.ZeroAddress.selector);
        new ChallengeManager(usdc, escrow, ReceiptRegistry(address(0)), vault, anchor, reserve);
    }

    function test_constructorRejectsZeroVault() public {
        vm.expectRevert(IChallengeManager.ZeroAddress.selector);
        new ChallengeManager(usdc, escrow, reg, StakeVault(address(0)), anchor, reserve);
    }

    function test_constructorRejectsZeroAnchor() public {
        vm.expectRevert(IChallengeManager.ZeroAddress.selector);
        new ChallengeManager(usdc, escrow, reg, vault, ReputationAnchor(address(0)), reserve);
    }

    function test_constructorRejectsZeroReserve() public {
        vm.expectRevert(IChallengeManager.ZeroAddress.selector);
        new ChallengeManager(usdc, escrow, reg, vault, anchor, address(0));
    }
}
