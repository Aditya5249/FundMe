//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    address USER = makeAddr("user");
    uint256 paymentValue = 0.1 ether;
    uint256 initialBalance = 10 ether;
    DeployFundMe deployFundMe;

    function setUp() external {
        deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, initialBalance);
    }

    function testMinimumUsdIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5E18);
    }

    function testOwnerIsMsgSender() public view {
        console.log(msg.sender); 
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testVersionIsAccurate() public view {
        uint256 version = fundMe.getVersion();
        console.log("Version:", version);
        assertEq(version, 4);
    }

    function testFundMeFailWithoutEnoughEth() public {
        vm.expectRevert();
        fundMe.fund{value: 1e15}(); //sending 1 eth which is less than minimum usd
    }

    function testFundMeDataStructuresWork() public {
        vm.prank(USER);
        fundMe.fund{value: paymentValue}();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, paymentValue);
    }

    function testAddFundersToArray() public {
        vm.prank(USER);
        fundMe.fund{value: paymentValue}();
        address funderAddr = fundMe.getFunder(0);
        assertEq(funderAddr, USER);
    }

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: paymentValue}();
        _;
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.expectRevert();
        vm.prank(USER);
        fundMe.withdraw();
    }

    function testWithdrawFunctionWorksFromSingleSender() public funded {
        //arrange
        uint256 initialOwnerBalance = fundMe.getOwner().balance;
        uint256 intialContractBalance = address(fundMe).balance;
        //Act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();
        //Assert
        uint256 finalOwnerBalance = fundMe.getOwner().balance;
        uint256 finalContractBalance = address(fundMe).balance;
        assertEq(finalContractBalance, 0);
        assertEq(
            intialContractBalance + initialOwnerBalance,
            finalOwnerBalance
        );
    }

    function testWithdrawWorksForMultipleSender() public {
        //Arrange
        uint160 numberOfFunders = 10;
        uint160 funderIndex = 1;
        for (uint160 i = funderIndex; i <= numberOfFunders; i++) {
            hoax(address(i), paymentValue);
            fundMe.fund{value: paymentValue}();
        }
        uint256 initialOwnerBalance = fundMe.getOwner().balance;
        uint256 intialContractBalance = address(fundMe).balance;

        //Act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        //Assert
        uint256 finalContractBalance = address(fundMe).balance;
        uint256 finalOwnerBalance = fundMe.getOwner().balance;
        assertEq(finalContractBalance, 0);
        assertEq(
            intialContractBalance + initialOwnerBalance,
            finalOwnerBalance
        );
    }

    function testWithdrawWorksForMultipleSenderCheaper() public {
        //Arrange
        uint160 numberOfFunders = 10;
        uint160 funderIndex = 1;
        for (uint160 i = funderIndex; i <= numberOfFunders; i++) {
            hoax(address(i), paymentValue);
            fundMe.fund{value: paymentValue}();
        }
        uint256 initialOwnerBalance = fundMe.getOwner().balance;
        uint256 intialContractBalance = address(fundMe).balance;

        //Act
        vm.prank(fundMe.getOwner());
        fundMe.cheaperWithdraw();

        //Assert
        uint256 finalContractBalance = address(fundMe).balance;
        uint256 finalOwnerBalance = fundMe.getOwner().balance;
        assertEq(finalContractBalance, 0);
        assertEq(
            intialContractBalance + initialOwnerBalance,
            finalOwnerBalance
        );
    }
}
