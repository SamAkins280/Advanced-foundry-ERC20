//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {DeployOurToken} from "../script/DeployOurToken.s.sol";
import {Test} from "forge-std/Test.sol";
import {OurToken} from "../src/OurToken.sol";
import {StdCheats} from "forge-std/StdCheats.sol";

interface MintableToken {
    function mint(address, uint256) external;
}

contract OurTokenTest is Test {
    OurToken public ourToken;
    DeployOurToken public deployOurToken;

    address bob = makeAddr("bob");
    address alice = makeAddr("alice");

    uint256 constant STARTING_BALANCE = 100 ether;
    uint256 constant INITIAL_SUPPLY = 1000 ether; 

    function setUp() public {
        deployOurToken = new DeployOurToken();
        ourToken = deployOurToken.run();

        vm.prank(msg.sender);  // deployer is the owner of the token
        ourToken.transfer(bob, STARTING_BALANCE);

    }

    function testBobBalance() public view  {
        assertEq(STARTING_BALANCE, ourToken.balanceOf(bob));
    }

    function testAllowances() public {
        // transferfrom
        uint256 initialAllowance = 1000;

        // Bob approves alice to spend 1000 tokens on his behalf
        vm.prank(bob);
        ourToken.approve(alice, initialAllowance);

        uint256 transferAmount = 500;
        vm.prank(alice);
        ourToken.transferFrom(bob, alice, transferAmount);

        assertEq(ourToken.balanceOf(alice), transferAmount);
        assertEq(ourToken.balanceOf(bob), STARTING_BALANCE - transferAmount);

    }

    //Using AI
    function testInitialSupply() public view {
        assertEq(ourToken.totalSupply(), INITIAL_SUPPLY);
    }

    function testUsersCantMint() public {
        vm.expectRevert();
        MintableToken(address(ourToken)).mint(address(msg.sender), 1);
    }

    
//     // --- Allowance tests ---
    function testApproveSetsAllowance() public {
        vm.prank(bob);
        ourToken.approve(alice, 50 ether);

        uint256 allowanceAmt = ourToken.allowance(bob, alice);
        assertEq(allowanceAmt, 50 ether);
    }

}