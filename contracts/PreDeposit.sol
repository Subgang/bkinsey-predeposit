// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/**
 * @title PreDeposit
 * @notice Vault contract that accepts USDC.e or HONEY deposits and mints BKRECEIPT tokens
 * @dev Deposits are locked for 180 days from the last deposit. Only owner can withdraw pooled funds.
 */
contract PreDeposit is Ownable {
    using SafeERC20 for IERC20;

    // Token addresses on Berachain
    IERC20 public constant USDC_E = IERC20(0x64a3f6d2bb0CEfB958b5b2f98e85C4925eD7C82a);
    IERC20 public constant HONEY = IERC20(0xD0DA4769E8e2D431Bf1c6aC91C6e6e9061F8D2B);
    IERC20 public constant BKRECEIPT = IERC20(0x96cEb314DeEFECb0F60c26963Cd84E245DAC159a);

    // Lock period: 180 days in seconds
    uint256 public constant LOCK_PERIOD = 180 days;

    // User deposits tracking
    struct UserDeposit {
        uint256 usdceAmount;
        uint256 honeyAmount;
        uint256 unlockTime;
    }

    mapping(address => UserDeposit) public userDeposits;

    // Events
    event Deposited(address indexed user, address indexed token, uint256 amount, uint256 unlockTime);
    event Withdrawn(address indexed user, uint256 usdceAmount, uint256 honeyAmount);
    event OwnerWithdrawal(address indexed token, uint256 amount);

    constructor() Ownable(msg.sender) {}

    /**
     * @notice Deposit USDC.e and receive BKRECEIPT tokens 1:1
     * @param amount Amount of USDC.e to deposit
     */
    function depositUSDCe(uint256 amount) external {
        require(amount > 0, "Amount must be greater than 0");
        
        // Transfer USDC.e from user to contract
        USDC_E.safeTransferFrom(msg.sender, address(this), amount);
        
        // Update user deposit and reset lock timer
        UserDeposit storage deposit = userDeposits[msg.sender];
        deposit.usdceAmount += amount;
        deposit.unlockTime = block.timestamp + LOCK_PERIOD;
        
        // Mint BKRECEIPT tokens 1:1
        require(
            BKRECEIPT.transfer(msg.sender, amount),
            "BKRECEIPT transfer failed"
        );
        
        emit Deposited(msg.sender, address(USDC_E), amount, deposit.unlockTime);
    }

    /**
     * @notice Deposit HONEY and receive BKRECEIPT tokens 1:1
     * @param amount Amount of HONEY to deposit
     */
    function depositHONEY(uint256 amount) external {
        require(amount > 0, "Amount must be greater than 0");
        
        // Transfer HONEY from user to contract
        HONEY.safeTransferFrom(msg.sender, address(this), amount);
        
        // Update user deposit and reset lock timer
        UserDeposit storage deposit = userDeposits[msg.sender];
        deposit.honeyAmount += amount;
        deposit.unlockTime = block.timestamp + LOCK_PERIOD;
        
        // Mint BKRECEIPT tokens 1:1
        require(
            BKRECEIPT.transfer(msg.sender, amount),
            "BKRECEIPT transfer failed"
        );
        
        emit Deposited(msg.sender, address(HONEY), amount, deposit.unlockTime);
    }

    /**
     * @notice Withdraw deposited tokens after lock period
     * @dev User can only withdraw after 180 days from their last deposit
     */
    function withdraw() external {
        UserDeposit storage deposit = userDeposits[msg.sender];
        require(block.timestamp >= deposit.unlockTime, "Funds are still locked");
        require(deposit.usdceAmount > 0 || deposit.honeyAmount > 0, "No deposits to withdraw");

        uint256 usdceAmount = deposit.usdceAmount;
        uint256 honeyAmount = deposit.honeyAmount;

        // Reset user deposit
        deposit.usdceAmount = 0;
        deposit.honeyAmount = 0;
        deposit.unlockTime = 0;

        // Transfer tokens back to user
        if (usdceAmount > 0) {
            USDC_E.safeTransfer(msg.sender, usdceAmount);
        }
        if (honeyAmount > 0) {
            HONEY.safeTransfer(msg.sender, honeyAmount);
        }

        emit Withdrawn(msg.sender, usdceAmount, honeyAmount);
    }

    /**
     * @notice Owner can withdraw all pooled USDC.e at any time
     * @param amount Amount of USDC.e to withdraw
     */
    function ownerWithdrawUSDCe(uint256 amount) external onlyOwner {
        require(amount > 0, "Amount must be greater than 0");
        USDC_E.safeTransfer(owner(), amount);
        emit OwnerWithdrawal(address(USDC_E), amount);
    }

    /**
     * @notice Owner can withdraw all pooled HONEY at any time
     * @param amount Amount of HONEY to withdraw
     */
    function ownerWithdrawHONEY(uint256 amount) external onlyOwner {
        require(amount > 0, "Amount must be greater than 0");
        HONEY.safeTransfer(owner(), amount);
        emit OwnerWithdrawal(address(HONEY), amount);
    }

    /**
     * @notice Get user deposit information
     * @param user Address of the user
     * @return usdceAmount Amount of USDC.e deposited
     * @return honeyAmount Amount of HONEY deposited
     * @return unlockTime Timestamp when funds can be withdrawn
     */
    function getUserDeposit(address user) external view returns (
        uint256 usdceAmount,
        uint256 honeyAmount,
        uint256 unlockTime
    ) {
        UserDeposit memory deposit = userDeposits[user];
        return (deposit.usdceAmount, deposit.honeyAmount, deposit.unlockTime);
    }

    /**
     * @notice Check if user's funds are unlocked
     * @param user Address of the user
     * @return True if funds are unlocked, false otherwise
     */
    function isUnlocked(address user) external view returns (bool) {
        return block.timestamp >= userDeposits[user].unlockTime;
    }

    /**
     * @notice Get total USDC.e balance in the contract
     * @return Total USDC.e balance
     */
    function getTotalUSDCe() external view returns (uint256) {
        return USDC_E.balanceOf(address(this));
    }

    /**
     * @notice Get total HONEY balance in the contract
     * @return Total HONEY balance
     */
    function getTotalHONEY() external view returns (uint256) {
        return HONEY.balanceOf(address(this));
    }
}
