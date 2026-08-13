// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {
    EnglishAuction, 
    EnglishAuction__NotEnoughBid, 
    EnglishAuction__ExpiredAuction, 
    EnglishAuction__NotEnoughFunds, 
    EnglishAuction__AuctionNotEnded, 
    EnglishAuction__AlreadyEnded
} from "../src/EnglishAuction.sol";

contract EnglishAuctionTest is Test {
    EnglishAuction public auction;
    address public seller;
    address public buyer1;
    address public buyer2;

    function setUp() public {
        seller = address(0x123);
        buyer1 = address(0x456);
        buyer2 = address(0x789);

        // Fondeamos las direcciones con ETH para que puedan pujar
        vm.deal(buyer1, 10 ether);
        vm.deal(buyer2, 10 ether);

        // Hacemos que 'seller' despliegue el contrato para que sea el verdadero vendedor
        vm.prank(seller);
        auction = new EnglishAuction(300, 1 ether);
    }

    function test_InitialState() public view {
        assertEq(auction.seller(), seller, "Seller address mismatch");
        assertGt(auction.startAt(), 0, "Auction start time not set");
        assertGt(auction.endAt(), auction.startAt(), "Auction end time not set correctly");
    }

    function test_SuccessfulBid() public {
        vm.prank(buyer1);
        auction.bid{value: 2 ether}();
        assertEq(auction.highestBid(), 2 ether, "Highest bid amount mismatch");
        assertEq(auction.highestBidder(), buyer1, "Highest bidder address mismatch");
    }

    function test_OutbidRefund() public {
        vm.prank(buyer1);
        auction.bid{value: 2 ether}(); // Debe ser > 1 ether (startingBid)

        vm.prank(buyer2);
        auction.bid{value: 3 ether}();

        assertEq(auction.pendingReturns(buyer1), 2 ether, "Pending return for outbid user mismatch");
    }

    function test_RevertWhen_BidLowerOrEqual() public {
        vm.prank(buyer1);
        auction.bid{value: 2 ether}();

        // 💡 expectRevert() va JUSTO ANTES de la llamada que debe fallar
        vm.expectRevert(EnglishAuction__NotEnoughBid.selector);
        vm.prank(buyer2);
        auction.bid{value: 1 ether}();
    }

    function test_RevertWhen_BidAfterEndAt() public {
        vm.warp(block.timestamp + 301); // Move time forward to after auction end

        // 💡 expectRevert() va JUSTO ANTES de la puja
        vm.expectRevert(EnglishAuction__ExpiredAuction.selector);
        vm.prank(buyer1);
        auction.bid{value: 2 ether}();
    }

    function test_SuccessfulWithdraw() public {
        vm.prank(buyer1);
        auction.bid{value: 2 ether}();

        vm.prank(buyer2);
        auction.bid{value: 3 ether}();

        uint256 balanceBefore = buyer1.balance;

        vm.startPrank(buyer1);
        auction.withdraw();
        vm.stopPrank();

        assertEq(auction.pendingReturns(buyer1), 0, "pending return after withdraw should be 0");
        assertEq(buyer1.balance, balanceBefore + 2 ether, "Buyer1 balance should be refunded");
    }

    function test_RevertWhen_NoFundsToWithdraw() public {
        vm.prank(buyer1);
        auction.bid{value: 2 ether}();

        vm.prank(buyer2);
        auction.bid{value: 3 ether}();

        vm.startPrank(buyer1);
        auction.withdraw(); // Primer retiro exitoso

        // Segundo retiro debe fallar
        vm.expectRevert(EnglishAuction__NotEnoughFunds.selector);
        auction.withdraw();
        vm.stopPrank(); 
    }

    function test_RevertWhen_EndAuctionTooEarly() public {
        vm.expectRevert(EnglishAuction__AuctionNotEnded.selector);
        auction.endAuction();
    }

    function test_SuccessfulEndAuction() public {
        vm.prank(buyer1);
        auction.bid{value: 2 ether}();

        vm.warp(block.timestamp + 301); // Avanzar tiempo

        auction.endAuction();

        assertEq(auction.ended(), true, "Auction should be marked as ended");
        assertEq(seller.balance, 2 ether, "Seller should receive the highest bid amount");
    }

    function test_RevertWhen_AlreadyEnded() public {
        vm.prank(buyer1);
        auction.bid{value: 2 ether}();

        vm.warp(block.timestamp + 301); // Avanzar tiempo

        auction.endAuction(); // Primer cierre exitoso

        // Segundo cierre debe fallar
        vm.expectRevert(EnglishAuction__AlreadyEnded.selector);
        auction.endAuction();
    }
}