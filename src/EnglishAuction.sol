// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

/// @notice Custom errors for gas efficiency and clear debugging
error EnglishAuction__Reentrancy();
error EnglishAuction__ExpiredAuction();
error EnglishAuction__AuctionNotEnded();
error EnglishAuction__AlreadyEnded();
error EnglishAuction__NotEnoughBid();
error EnglishAuction__NotEnoughFunds();
error EnglishAuction__ErrorTransfer();
error EnglishAuction__TransferFailed();

/**
 * @title English Auction Smart Contract
 * @notice Implements a traditional ascending price auction with timestamp checks,
 * pull-over-push refund mechanism, and custom reentrancy protection.
 */
contract EnglishAuction {
    // --- State Variables ---

    /// @notice The seller receiving the highest bid at the end of the auction
    address payable public immutable seller;

    /// @notice Auction start timestamp
    uint256 public immutable startAt;

    /// @notice Auction end timestamp
    uint256 public immutable endAt;

    /// @notice The current highest bid amount
    uint256 public highestBid;

    /// @notice The address of the current highest bidder
    address public highestBidder;

    /// @notice Tracks pending ETH refunds for outbid users (Pull over Push pattern)
    mapping(address => uint256) public pendingReturns;

    /// @notice Lock flag for custom reentrancy guard
    bool private locked;

    /// @notice State flag to check if the auction has concluded
    bool public ended;

    // --- Modifiers ---

    /// @dev Prevents reentrant calls to protected functions
    modifier noReentrant() {
        if (locked) revert EnglishAuction__Reentrancy();
        locked = true;
        _;
        locked = false;
    }

    // --- Constructor ---

    /**
     * @param _duration Duration of the auction in seconds
     * @param _startingBid Minimum initial bid requirement
     */
    constructor(uint256 _duration, uint256 _startingBid) {
        seller = payable(msg.sender);
        startAt = block.timestamp;
        endAt = block.timestamp + _duration;
        highestBid = _startingBid;
    }

    // --- External Functions ---

    /**
     * @notice Places a bid in the auction.
     * @dev Follows Checks-Effects-Interactions (CEI).
     * Bidders must exceed the current highest bid.
     */
    function bid() external payable noReentrant {   
        // Checks: Ensure auction is still active and bid is sufficient
        if (block.timestamp >= endAt) revert EnglishAuction__ExpiredAuction();
        if (msg.value <= highestBid) revert EnglishAuction__NotEnoughBid();

        // Effects: Record previous bidder's pending refund
        if (highestBidder != address(0)) {
            pendingReturns[highestBidder] += highestBid;    
        }

        // Effects: Update highest bidder and bid amount
        highestBid = msg.value;
        highestBidder = msg.sender;
    }

    /**
     * @notice Allows outbid users to withdraw their refunded ETH.
     * @dev Implements Pull over Push to prevent DoS attacks and reentrancy risk.
     */
    function withdraw() external noReentrant {
        // Checks: Ensure caller has funds to withdraw
        uint256 amount = pendingReturns[msg.sender];
        if (amount == 0) revert EnglishAuction__NotEnoughFunds();
        
        // Effects: Reset balance before interaction to prevent reentrancy
        pendingReturns[msg.sender] = 0;
        
        // Interactions: Send ETH to caller
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        if (!success) revert EnglishAuction__ErrorTransfer();
    }

    /**
     * @notice Ends the auction and transfers the highest bid to the seller.
     * @dev Can be called by anyone after the duration has elapsed.
     */
    function endAuction() external noReentrant {
        // Checks: Ensure time expired and auction hasn't been closed yet
        if (block.timestamp < endAt) revert EnglishAuction__AuctionNotEnded();
        if (ended) revert EnglishAuction__AlreadyEnded();
        
        // Effects: Mark auction as finalized
        ended = true;

        // Interactions: Transfer winning bid to the seller if bids exist
        if (highestBidder != address(0)) {
            (bool success, ) = seller.call{value: highestBid}("");
            if (!success) revert EnglishAuction__TransferFailed();
        }
    }
}