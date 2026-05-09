// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title MultiSend
 * @author Your Name
 * @notice This contract allows a user to distribute Ether to multiple recipients equally in one transaction.
 * @dev Task 2 for CodeAlpha Blockchain Development Internship.
 */
contract MultiSend {

    // Event emitted when a multi-send transaction is successful
    event MultiSent(address indexed sender, uint256 totalAmount, uint256 recipientsCount);

    /**
     * @notice Sends equal amounts of Ether to an array of addresses.
     * @param _recipients The list of Ethereum addresses to receive the funds.
     */
    function sendEqualEther(address payable[] calldata _recipients) external payable {
        uint256 totalRecipients = _recipients.length;

        // --- Safety Checks (Validation) ---
        require(msg.value > 0, "No Ether sent with transaction");
        require(totalRecipients > 0, "Recipient list cannot be empty");

        // Calculate the exact amount for each recipient
        uint256 amountPerRecipient = msg.value / totalRecipients;
        
        // Ensure the calculated amount is greater than zero
        require(amountPerRecipient > 0, "Sent amount is too small to distribute");

        // --- Distribution Logic ---
        for (uint256 i = 0; i < totalRecipients; i++) {
            // Using low-level call for gas efficiency and safety
            (bool success, ) = _recipients[i].call{value: amountPerRecipient}("");
            
            // If one transfer fails, the whole transaction reverts to ensure fairness
            require(success, "Transfer failed to one of the recipients");
        }

        // Emit the event for blockchain tracking
        emit MultiSent(msg.sender, msg.value, totalRecipients);
    }

    /**
     * @notice Allows checking the balance of the contract (should be 0 after execution).
     * @return Current balance in Wei.
     */
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}