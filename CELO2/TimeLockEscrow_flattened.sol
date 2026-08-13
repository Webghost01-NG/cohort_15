// Sources flattened with hardhat v2.29.0 https://hardhat.org

// SPDX-License-Identifier: MIT

// File contracts/TimeLockEscrow.sol

// Original license: SPDX_License_Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title TimeLockEscrow
 * @notice A secure Decentralized Escrow system with timelock protection, dispute resolution,
 * and multi-party milestone settlement.
 */
contract TimeLockEscrow {
    enum DealState { Created, Completed, Disputed, Refunded, Resolved }

    struct Deal {
        uint256 id;
        address buyer;
        address seller;
        address arbiter;
        uint256 amount;
        uint256 releaseTime;
        DealState state;
    }

    uint256 public dealCount;
    mapping(uint256 => Deal) public deals;

    event DealCreated(uint256 indexed dealId, address indexed buyer, address indexed seller, address arbiter, uint256 amount, uint256 releaseTime);
    event PaymentReleased(uint256 indexed dealId, address seller, uint256 amount);
    event DisputeRaised(uint256 indexed dealId, address raisedBy);
    event DisputeResolved(uint256 indexed dealId, uint256 buyerShare, uint256 sellerShare);
    event DealRefunded(uint256 indexed dealId, address buyer, uint256 amount);

    /**
     * @notice Create a new escrow deal by depositing funds.
     */
    function createDeal(address seller, address arbiter, uint256 durationSeconds) external payable returns (uint256) {
        require(msg.value > 0, "TimeLockEscrow: deal amount must be > 0");
        require(seller != address(0) && seller != msg.sender, "TimeLockEscrow: invalid seller address");
        require(arbiter != address(0), "TimeLockEscrow: invalid arbiter address");

        dealCount++;
        uint256 releaseTime = block.timestamp + durationSeconds;

        deals[dealCount] = Deal({
            id: dealCount,
            buyer: msg.sender,
            seller: seller,
            arbiter: arbiter,
            amount: msg.value,
            releaseTime: releaseTime,
            state: DealState.Created
        });

        emit DealCreated(dealCount, msg.sender, seller, arbiter, msg.value, releaseTime);
        return dealCount;
    }

    /**
     * @notice Buyer releases funds to seller prior to or after release time.
     */
    function releasePayment(uint256 dealId) external {
        Deal storage deal = deals[dealId];
        require(deal.state == DealState.Created, "TimeLockEscrow: invalid deal state");
        require(msg.sender == deal.buyer, "TimeLockEscrow: only buyer can release payment");

        deal.state = DealState.Completed;
        (bool success, ) = payable(deal.seller).call{value: deal.amount}("");
        require(success, "TimeLockEscrow: payment transfer failed");

        emit PaymentReleased(dealId, deal.seller, deal.amount);
    }

    /**
     * @notice Either buyer or seller raises dispute before deal is completed/refunded.
     */
    function raiseDispute(uint256 dealId) external {
        Deal storage deal = deals[dealId];
        require(deal.state == DealState.Created, "TimeLockEscrow: deal not active");
        require(msg.sender == deal.buyer || msg.sender == deal.seller, "TimeLockEscrow: only buyer or seller can dispute");

        deal.state = DealState.Disputed;
        emit DisputeRaised(dealId, msg.sender);
    }

    /**
     * @notice Arbiter resolves dispute by splitting funds between buyer and seller.
     */
    function resolveDispute(uint256 dealId, uint256 buyerShare, uint256 sellerShare) external {
        Deal storage deal = deals[dealId];
        require(deal.state == DealState.Disputed, "TimeLockEscrow: deal not disputed");
        require(msg.sender == deal.arbiter, "TimeLockEscrow: only assigned arbiter can resolve");
        require(buyerShare + sellerShare == deal.amount, "TimeLockEscrow: shares must sum to total deal amount");

        deal.state = DealState.Resolved;

        if (buyerShare > 0) {
            (bool successBuyer, ) = payable(deal.buyer).call{value: buyerShare}("");
            require(successBuyer, "TimeLockEscrow: buyer transfer failed");
        }

        if (sellerShare > 0) {
            (bool successSeller, ) = payable(deal.seller).call{value: sellerShare}("");
            require(successSeller, "TimeLockEscrow: seller transfer failed");
        }

        emit DisputeResolved(dealId, buyerShare, sellerShare);
    }

    /**
     * @notice Buyer refunds funds if release time has passed and deal is still active.
     */
    function refundBuyer(uint256 dealId) external {
        Deal storage deal = deals[dealId];
        require(deal.state == DealState.Created, "TimeLockEscrow: deal not active");
        require(msg.sender == deal.buyer, "TimeLockEscrow: only buyer can initiate refund");
        require(block.timestamp >= deal.releaseTime, "TimeLockEscrow: release time not reached");

        deal.state = DealState.Refunded;
        (bool success, ) = payable(deal.buyer).call{value: deal.amount}("");
        require(success, "TimeLockEscrow: refund transfer failed");

        emit DealRefunded(dealId, deal.buyer, deal.amount);
    }

    /**
     * @notice View details of a deal.
     */
    function getDeal(uint256 dealId) external view returns (Deal memory) {
        return deals[dealId];
    }
}
