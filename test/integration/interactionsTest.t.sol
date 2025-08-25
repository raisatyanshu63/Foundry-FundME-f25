// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract InteractionsTest is Test {
    FundMe fundme;
    address USER = makeAddr("user");
    uint256 public constant SEND_VALUE = 1 ether;
    uint256 public constant STARTING_BALANCE = 100 ether;

    function setUp() external {
        DeployFundMe deploy = new DeployFundMe();
        fundme = deploy.run();
        vm.deal(USER, STARTING_BALANCE);
    }

    function testUserCanFundAndOwnerCanWithdraw() public {
        // User funds the contract
        vm.prank(USER);
        fundme.fund{value: SEND_VALUE}();

        // Check that funding worked
        assertEq(fundme.getAddressToAmountFunded(USER), SEND_VALUE);
        assertEq(fundme.getFunder(0), USER);

        // Owner withdraws funds
        vm.prank(fundme.getOwner());
        fundme.withdraw();

        // Check that withdrawal worked
        assertEq(address(fundme).balance, 0);
    }

    function testUserCanFundAndOwnerCanUseCheaperWithdraw() public {
        // User funds the contract
        vm.prank(USER);
        fundme.fund{value: SEND_VALUE}();

        // Check that funding worked
        assertEq(fundme.getAddressToAmountFunded(USER), SEND_VALUE);
        assertEq(fundme.getFunder(0), USER);

        // Owner withdraws funds using cheaper method
        vm.prank(fundme.getOwner());
        fundme.cheaperWithdraw();

        // Check that withdrawal worked
        assertEq(address(fundme).balance, 0);
    }
}
