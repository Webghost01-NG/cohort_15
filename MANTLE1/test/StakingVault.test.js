const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("StakingVault Contract (MANTLE1)", function () {
  let StakingVault;
  let vault;
  let owner;
  let user1;
  let user2;
  const rewardRate = 1000000n; // wei per sec

  beforeEach(async function () {
    [owner, user1, user2] = await ethers.getSigners();
    StakingVault = await ethers.getContractFactory("StakingVault");
    vault = await StakingVault.deploy(rewardRate);
    await vault.waitForDeployment();

    // Fund vault for rewards
    await owner.sendTransaction({
      to: await vault.getAddress(),
      value: ethers.parseEther("1.0")
    });
  });

  it("Should set the correct owner and reward rate", async function () {
    expect(await vault.owner()).to.equal(owner.address);
    expect(await vault.rewardRatePerSecond()).to.equal(rewardRate);
  });

  it("Should allow user to stake tokens", async function () {
    const stakeAmount = ethers.parseEther("0.1");
    await expect(vault.connect(user1).stake({ value: stakeAmount }))
      .to.emit(vault, "Staked")
      .withArgs(user1.address, stakeAmount);

    const stakeInfo = await vault.stakes(user1.address);
    expect(stakeInfo.amount).to.equal(stakeAmount);
    expect(await vault.totalStaked()).to.equal(stakeAmount);
  });

  it("Should allow user to withdraw staked funds with rewards", async function () {
    const stakeAmount = ethers.parseEther("0.1");
    await vault.connect(user1).stake({ value: stakeAmount });

    await ethers.provider.send("evm_increaseTime", [100]);
    await ethers.provider.send("evm_mine");

    await expect(vault.connect(user1).withdraw(stakeAmount))
      .to.emit(vault, "Withdrawn");

    const stakeInfo = await vault.stakes(user1.address);
    expect(stakeInfo.amount).to.equal(0n);
  });

  it("Should allow emergency withdraw of principal", async function () {
    const stakeAmount = ethers.parseEther("0.1");
    await vault.connect(user1).stake({ value: stakeAmount });

    await expect(vault.connect(user1).emergencyWithdraw())
      .to.emit(vault, "EmergencyWithdrawn")
      .withArgs(user1.address, stakeAmount);

    const stakeInfo = await vault.stakes(user1.address);
    expect(stakeInfo.amount).to.equal(0n);
  });
});
