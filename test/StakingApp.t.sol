// SPDX-License-Identifier: MIT

pragma solidity 0.8.37;

import "forge-std/Test.sol";
import "../src/StakingToken.sol";
import "../src/StakingApp.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

contract StakingAppTest is Test {
    StakingApp stakingApp;
    StakingToken stakingToken;

    // StakingToken params
    string name_ = "Staking Token";
    string symbol_ = "STK";
    uint256 initialSupply_ = 10;

    // StakingApp params
    address owner_ = vm.addr(1);
    uint256 stakingPeriod_ = 10000000000000;
    uint256 stakingFixedAmount_ = 10;
    uint256 reward_ = 1 ether;

    address randomUser = vm.addr(2);

    function setUp() external {
        stakingToken = new StakingToken(name_, symbol_, initialSupply_);
        stakingApp = new StakingApp(address(stakingToken), owner_, stakingPeriod_, stakingFixedAmount_, reward_);
    }

    function testStakingTokenCorrectlyDeployed() external view {
        assert(address(stakingToken) != address(0));
    }

    function testStakingAppCorrectlyDeployed() external view {
        assert(address(stakingApp) != address(0));
    }

    function testchangeStakingPeriodNotOwner() external {
        uint256 newStakingPeriod_ = 1;
        vm.expectRevert();

        stakingApp.changeStakingPeriod(newStakingPeriod_);
    }

    function testchangeStakingPeriodOwner() external {
        vm.startPrank(owner_);

        uint256 newStakingPeriod_ = 1;

        uint256 stakingPeriodBefore = stakingApp.stakingPeriod();
        stakingApp.changeStakingPeriod(newStakingPeriod_);
        uint256 stakingPeriodAfter = stakingApp.stakingPeriod();

        assert(stakingPeriodBefore != newStakingPeriod_);
        assert(stakingPeriodAfter == newStakingPeriod_);

        vm.stopPrank();
    }

    function testContractReceiveEtherCorrectly() external {
        vm.startPrank(owner_);
        uint256 etherValue = 1 ether;
        vm.deal(owner_, etherValue);

        uint256 balanceBefore = address(stakingApp).balance;

        (bool success,) = address(stakingApp).call{value: etherValue}("");

        uint256 balanceAfter = address(stakingApp).balance;

        require(success, "Transfer failed");

        assert(balanceBefore != balanceAfter);
        assert(balanceAfter == balanceBefore + etherValue);

        vm.stopPrank();
    }

    function testDepositTokenIncorrectAmountShouldRevert() external {
        vm.startPrank(randomUser);

        uint256 depositAmount = 1;
        vm.expectRevert("Incorrect amount");
        stakingApp.depositTokens(depositAmount);

        vm.stopPrank();
    }

    function testDepositTokenCorrectly() external {
        vm.startPrank(randomUser);

        uint256 balanceBefore = stakingApp.userBalance(randomUser);
        uint256 elapsedPeriodBefore = stakingApp.userElapsedPeriod(randomUser);

        uint256 tokenAmount = stakingApp.stakingFixedAmount();
        stakingToken.mint(tokenAmount);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount);
        stakingApp.depositTokens(tokenAmount);

        uint256 balanceAfter = stakingApp.userBalance(randomUser);
        uint256 elapsedPeriodAfter = stakingApp.userElapsedPeriod(randomUser);

        assert(balanceAfter == balanceBefore + tokenAmount);
        assert(elapsedPeriodBefore == 0);
        assert(elapsedPeriodAfter == block.timestamp);

        vm.stopPrank();
    }

    function testUserCanNotDepositMoreThanOnce() external {
        vm.startPrank(randomUser);

        uint256 balanceBefore = stakingApp.userBalance(randomUser);
        uint256 elapsedPeriodBefore = stakingApp.userElapsedPeriod(randomUser);

        uint256 tokenAmount = stakingApp.stakingFixedAmount();
        stakingToken.mint(tokenAmount);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount);
        stakingApp.depositTokens(tokenAmount);

        uint256 balanceAfter = stakingApp.userBalance(randomUser);
        uint256 elapsedPeriodAfter = stakingApp.userElapsedPeriod(randomUser);

        assert(balanceAfter == balanceBefore + tokenAmount);
        assert(elapsedPeriodBefore == 0);
        assert(elapsedPeriodAfter == block.timestamp);

        stakingToken.mint(tokenAmount);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount);
        vm.expectRevert("User already deposited");
        stakingApp.depositTokens(tokenAmount);

        vm.stopPrank();
    }

    function testUserCanOnlyWithdrawZeroWithoutDeposit() external {
        vm.startPrank(randomUser);

        uint256 balanceBefore = stakingApp.userBalance(randomUser);

        stakingApp.withdrawTokens();

        uint256 balanceAfter = stakingApp.userBalance(randomUser);

        assert(balanceAfter == balanceBefore);

        vm.stopPrank();
    }

    function testUserWithdrawTokensCorrectly() external {
        vm.startPrank(randomUser);

        uint256 balanceBefore = stakingApp.userBalance(randomUser);
        uint256 elapsedPeriodBefore = stakingApp.userElapsedPeriod(randomUser);

        uint256 tokenAmount = stakingApp.stakingFixedAmount();
        stakingToken.mint(tokenAmount);
        IERC20(stakingToken).approve(address(stakingApp), tokenAmount);
        stakingApp.depositTokens(tokenAmount);

        uint256 balanceAfter = stakingApp.userBalance(randomUser);
        uint256 elapsedPeriodAfter = stakingApp.userElapsedPeriod(randomUser);

        assert(balanceAfter == balanceBefore + tokenAmount);
        assert(elapsedPeriodBefore == 0);
        assert(elapsedPeriodAfter == block.timestamp);

        uint256 balanceBeforeWithdraw = IERC20(stakingToken).balanceOf(randomUser);
        uint256 balanceInMapping = stakingApp.userBalance(randomUser);

        stakingApp.withdrawTokens();

        uint256 balanceAfterWithdraw = IERC20(stakingToken).balanceOf(randomUser);

        assert(balanceAfterWithdraw == balanceBeforeWithdraw + balanceInMapping);

        vm.stopPrank();
    }
}

