//SPDX-License-Identifier:MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/Test.sol";
import {DevOpsTools} from "../lib/foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundFundMe is Script {
    uint256 sendValue = 0.1 ether;
    function fundFundMe(address most_recently_deployed_script) public {
        vm.startBroadcast();
        FundMe(payable(most_recently_deployed_script)).fund{value: sendValue}();
        vm.stopBroadcast();
        console.log("Funded FundMe with %s", sendValue);
    }

    function run() external {
        address most_recently_deployed = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );
        fundFundMe(most_recently_deployed);
    }
}

contract WithdrawFundMe is Script {
    function withdrawFundMe(address most_recently_deployed_script) public {
        require(most_recently_deployed_script.balance>0,"Does not have any ETH to withdraw");
        vm.startBroadcast();
        FundMe(payable(most_recently_deployed_script)).withdraw();
        vm.stopBroadcast();
        console.log("Withdraw FundMe balance!");
    }

    function run() external {
        address most_recently_deployed = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );
        withdrawFundMe(most_recently_deployed);
    }
}
