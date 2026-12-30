// SPDX-License-Identifier: MIT

pragma solidity 0.8.37;

import "forge-std/Test.sol";
import "../src/StakingToken.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

contract StakingTokenTest is Test {
 
    StakingToken stakingToken;
    string name = "Staking Token";
    string symbol = "STK";
    address randomUser = vm.addr(1);

    function setUp() public {
        stakingToken = new StakingToken("Staking Token", "STK", 1000);
    }

    function testStakingTokenMintsCorrectly() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 1 ether; //1 ether = 10^18 wei

        // Previous token balance
        uint256 balanceBefore_ = IERC20(address(stakingToken)).balanceOf(randomUser);
        
        stakingToken.mint(amount_);
        
        // After balance token
        uint256 balanceAfter_ = IERC20(address(stakingToken)).balanceOf(randomUser);

        assert(balanceAfter_ - balanceBefore_ == amount_);

        vm.stopPrank();

    }
    
}