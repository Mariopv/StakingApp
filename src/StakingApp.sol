// SPDX-License-Identifier: MIT

pragma solidity 0.8.37;

import "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

contract StakingApp is Ownable {
    // 1. Staking token address
    //2. Admin

    // Reward:
    // Staking fixed amount:10 tokens
    // Staking period: 1 day (user can claim reward every day)

    // Variables
    address public stakingToken;
    uint256 public stakingPeriod;
    uint256 public stakingFixedAmount;
    uint256 public reward;
    mapping(address => uint256) public userBalance;
    mapping(address => uint256) public userElapsedPeriod;

    // Events
    event ChangeStakingPeriod(uint256 newStakingPeriod_);
    event DepositTokens(address userAddress_, uint256 amount_);
    event Withdrawtokens(address userAddress_, uint256 amount_);
    event EtherSent(uint256 amount_);

    constructor(
        address stakingToken_,
        address owner_,
        uint256 stakingPeriod_,
        uint256 stakingFixedAmount_,
        uint256 reward_
    ) Ownable(owner_) {
        stakingToken = stakingToken_;
        stakingPeriod = stakingPeriod_;
        stakingFixedAmount = stakingFixedAmount_;
        reward = reward_;
    }

    // Functions

    // External functions

    // 1. Deposit
    function depositTokens(uint256 tokensAmount_) external {
        require(tokensAmount_ == stakingFixedAmount, "Incorrect amount");
        require(userBalance[msg.sender] == 0, "User already deposited");

        IERC20(stakingToken).transferFrom(msg.sender, address(this), tokensAmount_);
        userBalance[msg.sender] += tokensAmount_;
        userElapsedPeriod[msg.sender] = block.timestamp;

        emit DepositTokens(msg.sender, tokensAmount_);
    }

    // 2. Withdraw
    function withdrawTokens() external {
        uint256 userBalance_ = userBalance[msg.sender];
        userBalance[msg.sender] = 0;
        IERC20(stakingToken).transfer(msg.sender, userBalance_);

        emit Withdrawtokens(msg.sender, userBalance_);
    }

    // 3. Claim rewards
    function claimRewards() external {
        // Check balance
        require(userBalance[msg.sender] == stakingFixedAmount, "Not staking");

        // Calculate reward amount
        uint256 elapsepPeriod = block.timestamp - userElapsedPeriod[msg.sender];
        require(elapsepPeriod >= stakingPeriod, "Need to wait");

        // Update state
        userElapsedPeriod[msg.sender] = block.timestamp;

        // Transfer reward
        (bool success,) = msg.sender.call{value: reward}("");
        require(success, "Transfer failed");
    }

    // function feedContract() external payable onlyOwner {}
    receive() external payable onlyOwner {
        emit EtherSent(msg.value);
    }

    function changeStakingPeriod(uint256 newStakingPeriod_) external onlyOwner {
        stakingPeriod = newStakingPeriod_;
        emit ChangeStakingPeriod(newStakingPeriod_);
    }
    // Internal functions
}
