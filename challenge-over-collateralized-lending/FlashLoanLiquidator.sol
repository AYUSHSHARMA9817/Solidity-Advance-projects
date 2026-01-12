// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Lending } from "./Lending.sol";
import { CornDEX } from "./CornDEX.sol";
import { Corn } from "./Corn.sol";

/**
 * @notice For Side quest only
 * @notice This contract is used to liquidate unsafe positions by using a flash loan to borrow CORN to liquidate the position
 * then swapping the returned ETH for CORN for repaying the flash loan
 */
contract FlashLoanLiquidator{
    Lending i_lending;
    CornDEX i_cornDEX;
    Corn i_corn;

    constructor(address _lending, address _cornDEX, address _corn) {
        i_lending = Lending(_lending);
        i_cornDEX = CornDEX(_cornDEX);
        i_corn = Corn(_corn);
        // Approve the lending contract to spend the tokens
        i_corn.approve(address(i_lending), type(uint256).max);
    }

    function executeOperation(uint256 amount, address initiator, address toliquidate) public returns(bool){
        i_lending.liquidate(toliquidate);

        uint256 ethreserve = address(i_cornDEX).balance;
        uint256 tokenreserve = i_corn.balanceOf(address(i_cornDEX));
        uint256 ethinput = i_cornDEX.calculateXInput(amount, ethreserve, tokenreserve);

        i_cornDEX.swap{value:ethinput}(ethinput);
        if (address(this).balance > 0) {
            (bool success, ) = payable(initiator).call{value: address(this).balance}("");
            require(success, "Failed to send ETH back to initiator");
        }

        return true;
    }

    receive() external payable {}
}