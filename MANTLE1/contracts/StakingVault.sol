// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title StakingVault
 * @notice A yield-bearing staking vault contract that allows users to deposit native currency,
 * earn periodic rewards, and withdraw funds with interest.
 */
contract StakingVault {
    address public owner;
    uint256 public rewardRatePerSecond;
    uint256 public totalStaked;
    bool public paused;

    struct StakeInfo {
        uint256 amount;
        uint256 lastUpdatedTime;
        uint256 accumulatedRewards;
    }

    mapping(address => StakeInfo) public stakes;

    event Staked(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount, uint256 reward);
    event RewardClaimed(address indexed user, uint256 reward);
    event EmergencyWithdrawn(address indexed user, uint256 amount);
    event PausedStateChanged(bool isPaused);

    modifier onlyOwner() {
        require(msg.sender == owner, "StakingVault: caller is not the owner");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "StakingVault: staking is paused");
        _;
    }

    constructor(uint256 _rewardRatePerSecond) payable {
        owner = msg.sender;
        rewardRatePerSecond = _rewardRatePerSecond;
    }

    /**
     * @notice Deposit native tokens to stake in the vault.
     */
    function stake() external payable whenNotPaused {
        require(msg.value > 0, "StakingVault: cannot stake 0");

        StakeInfo storage userStake = stakes[msg.sender];
        if (userStake.amount > 0) {
            uint256 pending = calculateReward(msg.sender);
            userStake.accumulatedRewards += pending;
        }

        userStake.amount += msg.value;
        userStake.lastUpdatedTime = block.timestamp;
        totalStaked += msg.value;

        emit Staked(msg.sender, msg.value);
    }

    /**
     * @notice Calculate pending rewards for a given account.
     */
    function calculateReward(address account) public view returns (uint256) {
        StakeInfo memory userStake = stakes[account];
        if (userStake.amount == 0) return userStake.accumulatedRewards;

        uint256 duration = block.timestamp - userStake.lastUpdatedTime;
        uint256 reward = (userStake.amount * duration * rewardRatePerSecond) / 1e18;
        return userStake.accumulatedRewards + reward;
    }

    /**
     * @notice Withdraw staked amount and pending rewards.
     */
    function withdraw(uint256 amount) external {
        StakeInfo storage userStake = stakes[msg.sender];
        require(userStake.amount >= amount, "StakingVault: insufficient staked balance");

        uint256 reward = calculateReward(msg.sender);
        userStake.accumulatedRewards = 0;
        userStake.amount -= amount;
        userStake.lastUpdatedTime = block.timestamp;
        totalStaked -= amount;

        uint256 totalPayout = amount + reward;
        require(address(this).balance >= totalPayout, "StakingVault: vault insufficient balance for rewards");

        (bool success, ) = payable(msg.sender).call{value: totalPayout}("");
        require(success, "StakingVault: transfer failed");

        emit Withdrawn(msg.sender, amount, reward);
    }

    /**
     * @notice Claim accumulated rewards without unstaking principal.
     */
    function claimReward() external {
        uint256 reward = calculateReward(msg.sender);
        require(reward > 0, "StakingVault: no reward to claim");

        StakeInfo storage userStake = stakes[msg.sender];
        userStake.accumulatedRewards = 0;
        userStake.lastUpdatedTime = block.timestamp;

        require(address(this).balance >= reward, "StakingVault: vault insufficient balance");
        (bool success, ) = payable(msg.sender).call{value: reward}("");
        require(success, "StakingVault: reward transfer failed");

        emit RewardClaimed(msg.sender, reward);
    }

    /**
     * @notice Fund the vault with rewards.
     */
    function fundVault() external payable onlyOwner {}

    /**
     * @notice Toggle emergency pause state.
     */
    function setPaused(bool _paused) external onlyOwner {
        paused = _paused;
        emit PausedStateChanged(_paused);
    }

    /**
     * @notice Emergency withdraw principal only without rewards.
     */
    function emergencyWithdraw() external {
        StakeInfo storage userStake = stakes[msg.sender];
        uint256 amount = userStake.amount;
        require(amount > 0, "StakingVault: no stake to withdraw");

        userStake.amount = 0;
        userStake.accumulatedRewards = 0;
        totalStaked -= amount;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "StakingVault: emergency withdraw failed");

        emit EmergencyWithdrawn(msg.sender, amount);
    }

    receive() external payable {}
}
