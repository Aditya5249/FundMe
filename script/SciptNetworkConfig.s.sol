//SPDX-License-Identifier:MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mock/MockV3Aggregator.sol";

contract ScriptNetworkConfig is Script{
    uint8 private constant DECIMALS=8;
    int256 private constant INITIAL_ANSWER=2000e8;
    struct NetConfig {
        address priceFeed;
    }
    NetConfig public activeNetworkConfig;
    constructor() {
        if(block.chainid==11155111){
            activeNetworkConfig=getSepoliaEthConfig();
        }
        else if(block.chainid==1)
        {
            activeNetworkConfig=getEthMainnetConfig();
        }
        else{
            activeNetworkConfig=getAnvilConfig();
        }
    }

    function getSepoliaEthConfig() private pure returns(NetConfig memory){
        NetConfig memory sepoliaEthConfig=NetConfig({priceFeed:0x694AA1769357215DE4FAC081bf1f309aDC325306});
        return sepoliaEthConfig;
    }

    function getEthMainnetConfig() private pure returns(NetConfig memory)
    {
        NetConfig memory ethMainnetConfig=NetConfig({priceFeed:0x5147eA642CAEF7BD9c1265AadcA78f997AbB9649});
        return ethMainnetConfig;
    }

    function getAnvilConfig() private returns(NetConfig memory)
    {
        if(activeNetworkConfig.priceFeed!=address(0))//if we have already deployed mock price feed
        {
            return activeNetworkConfig;  
        }
        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed=new MockV3Aggregator(DECIMALS,INITIAL_ANSWER);
        vm.stopBroadcast();
        NetConfig memory anvilConfig=NetConfig({priceFeed:address(mockPriceFeed)});
        return anvilConfig;
    }
}
