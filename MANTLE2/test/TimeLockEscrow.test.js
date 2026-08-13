const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("TimeLockEscrow Contract (MANTLE2)", function () {
  let TimeLockEscrow;
  let escrow;
  let buyer;
  let seller;
  let arbiter;

  beforeEach(async function () {
    [buyer, seller, arbiter] = await ethers.getSigners();
    TimeLockEscrow = await ethers.getContractFactory("TimeLockEscrow");
    escrow = await TimeLockEscrow.deploy();
    await escrow.waitForDeployment();
  });

  it("Should create a deal successfully", async function () {
    const dealAmount = ethers.parseEther("0.5");
    const duration = 3600; // 1 hour

    await expect(escrow.connect(buyer).createDeal(seller.address, arbiter.address, duration, { value: dealAmount }))
      .to.emit(escrow, "DealCreated");

    const deal = await escrow.getDeal(1);
    expect(deal.buyer).to.equal(buyer.address);
    expect(deal.seller).to.equal(seller.address);
    expect(deal.arbiter).to.equal(arbiter.address);
    expect(deal.amount).to.equal(dealAmount);
  });

  it("Should allow buyer to release payment to seller", async function () {
    const dealAmount = ethers.parseEther("0.5");
    await escrow.connect(buyer).createDeal(seller.address, arbiter.address, 3600, { value: dealAmount });

    const initialSellerBal = await ethers.provider.getBalance(seller.address);
    await expect(escrow.connect(buyer).releasePayment(1))
      .to.emit(escrow, "PaymentReleased")
      .withArgs(1, seller.address, dealAmount);

    const finalSellerBal = await ethers.provider.getBalance(seller.address);
    expect(finalSellerBal - initialSellerBal).to.equal(dealAmount);
  });

  it("Should resolve disputes when raised", async function () {
    const dealAmount = ethers.parseEther("1.0");
    await escrow.connect(buyer).createDeal(seller.address, arbiter.address, 3600, { value: dealAmount });

    await escrow.connect(buyer).raiseDispute(1);

    const buyerShare = ethers.parseEther("0.4");
    const sellerShare = ethers.parseEther("0.6");

    await expect(escrow.connect(arbiter).resolveDispute(1, buyerShare, sellerShare))
      .to.emit(escrow, "DisputeResolved")
      .withArgs(1, buyerShare, sellerShare);
  });

  it("Should allow buyer refund after release time", async function () {
    const dealAmount = ethers.parseEther("0.2");
    const duration = 10;
    await escrow.connect(buyer).createDeal(seller.address, arbiter.address, duration, { value: dealAmount });

    await ethers.provider.send("evm_increaseTime", [20]);
    await ethers.provider.send("evm_mine");

    await expect(escrow.connect(buyer).refundBuyer(1))
      .to.emit(escrow, "DealRefunded")
      .withArgs(1, buyer.address, dealAmount);
  });
});
