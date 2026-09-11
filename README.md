# 💰 English Auction System (Foundry & DeFi)

A production-ready, gas-optimized, and security-focused English Auction smart contract built using the **Foundry** framework.

![Solidity](https://img.shields.io/badge/Solidity-0.8.35-blue)
![Foundry](https://img.shields.io/badge/Framework-Foundry-orange)
![Coverage](https://img.shields.io/badge/Coverage-96.55%25-brightgreen)
![License](https://img.shields.io/badge/License-MIT-green)

---

## 📌 Overview

This repository implements a decentralized English Auction mechanism where bidders compete by offering increasingly higher ETH amounts before a predefined deadline. The project demonstrates best practices in Smart Contract Security, Gas Optimization, and Property-Based Fuzzing.

### Key Architectural Features:
- **Pull-Over-Push Payments:** Outbid users manually withdraw their funds via `pendingReturns` to prevent Denial of Service (DoS) with revert attacks.
- **Gas Optimization:** Uses Custom Errors instead of string-based `require` statements to significantly reduce gas consumption.
- **Reentrancy Protection:** Enforces the strict **Checks-Effects-Interactions (CEI)** pattern across all state-changing and withdrawal operations.

---

## 📊 Test Coverage & Quality Assurance

The suite includes **Unit Testing**, **Fuzzing**, and **Static Analysis**, achieving **96.55% overall line coverage**.

```text
╭------------------------+----------------+----------------+---------------+---------------╮
| File                   | % Lines        | % Statements   | % Branches    | % Funcs       |
+==========================================================================================+
| src/EnglishAuction.sol | 96.55% (28/29) | 90.62% (29/32) | 70.00% (7/10) | 100.00% (5/5) |
|------------------------+----------------+----------------+---------------+---------------|
| Total                  | 96.55% (28/29) | 90.62% (29/32) | 70.00% (7/10) | 100.00% (5/5) |
╰------------------------+----------------+----------------+---------------+---------------╯
```
### 1. Unit & Fuzz Testing (forge-std)
- **Unit Tests (EnglishAuction.t.sol):** Asserts time-warp conditions (vm.warp), identity manipulation (vm.prank), and custom revert behaviors (vm.expectRevert).

- **Fuzz Testing (EnglishAuctionFuzzy.t.sol):** Evaluates bounded inputs across 256 random execution runs per property test to ensure robust state management under dynamic conditions.

### 2. Static Security Analysis (Slither)
Audited via Slither to detect potential reentrancy hazards, uninitialized variables, or gas inefficiencies.
- Detailed output available in reports/slither-report.txt.

## 🛠️ Usage & Commands
Prerequisites
- Git
- Foundry

Installation
```Bash
git clone https://github.com/eparreno1989/Foundry-DeFi-Auction-System.git
cd Foundry-DeFi-Auction-System
forge install
```

Run Tests & Coverage
```Bash
# Run unit and fuzz tests
forge test -vvv

# Generate coverage report
forge coverage
```

---

## 📄 Smart Contract Core Methods

| Method | Type | Description |
| :--- | :--- | :--- |
| `bid()` | `payable` | Places a higher bid before `endAt`. Reverts if lower than highest bid. |
| `withdraw()` | `external` | Allows outbid participants to claim their pending ETH safely. |
| `endAuction()` | `external` | Finalizes the auction after expiration and transfers highest bid to seller. |

---

## 👤 Author
**Erick Parreño**

- **Role:** Computer Engineer & Web3 / Smart Contract Developer

- **GitHub:** @eparreno1989
