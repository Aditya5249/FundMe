//SPDX-License-Identifier:MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe,WithdrawFundMe} from "../../script/interactions.s.sol";

contract interactionTest is Test {
    FundMe fundMe;
    address USER = makeAddr("user");
    uint256 paymentValue = 0.1 ether;
    uint256 initialBalance = 10 ether;

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, initialBalance);
    }

    function testUserCanFundInteractions() public {
        uint256 originalFundMeBalance = address(fundMe).balance;

        vm.prank(USER);
        fundMe.fund{value: paymentValue}();

        uint256 finalContractBalance = address(fundMe).balance;

        assertEq(finalContractBalance, originalFundMeBalance + paymentValue);
    }


    function testUserCanWithdrawInteractions() public {
        uint256 preUserBalance = address(USER).balance;
        uint256 preOwnerBalance = address(fundMe.getOwner()).balance;
        uint256 originalFundMeBalance = address(fundMe).balance;

        // Using vm.prank to simulate funding from the USER address
        vm.prank(USER);
        fundMe.fund{value: paymentValue}();
        WithdrawFundMe withdrawFundMe = new WithdrawFundMe();
        withdrawFundMe.withdrawFundMe(address(fundMe));

        uint256 afterUserBalance = address(USER).balance;
        uint256 afterOwnerBalance = address(fundMe.getOwner()).balance;

        assert(address(fundMe).balance == 0);
        assertEq(afterUserBalance + paymentValue, preUserBalance);
        assertEq(preOwnerBalance + paymentValue + originalFundMeBalance, afterOwnerBalance);
    }

}
