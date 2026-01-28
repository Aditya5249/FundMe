//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {ScriptNetworkConfig} from "./SciptNetworkConfig.s.sol";
import {console} from "forge-std/Test.sol";

contract DeployFundMe is Script {
    function run() external returns (FundMe) {
        ScriptNetworkConfig networkConfig=new ScriptNetworkConfig();
        (address ethUSDPriceFeed)=networkConfig.activeNetworkConfig();
        console.log(ethUSDPriceFeed);
        vm.startBroadcast();
        FundMe fundMe = new FundMe(ethUSDPriceFeed);
        vm.stopBroadcast();
        return fundMe;
    }
}
