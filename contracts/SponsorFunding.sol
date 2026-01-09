// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

interface ICrowdFunding {
    function totalFunded() external view returns (uint256);
}

contract SponsorFunding is Ownable {
    IERC20 public token;
    ICrowdFunding public crowdFunding;

    uint256 public sponsorshipPercentage;

    event SponsorshipSent(uint256 amount);

    constructor(
        address _tokenAddress,
        address _crowdFundingAddress,
        uint256 _percentage
    ) Ownable(msg.sender) {
        require(_percentage > 0 && _percentage <= 100, "Invalid percentage");

        token = IERC20(_tokenAddress);
        crowdFunding = ICrowdFunding(_crowdFundingAddress);
        sponsorshipPercentage = _percentage;
    }

    // Cumpara tokeni pentru sponsorizare (doar owner)
    function buyTokensForSponsorship() external payable onlyOwner {
        require(msg.value > 0, "Must send ETH");

        (bool success, ) = address(token).call{value: msg.value}(
            abi.encodeWithSignature("buyTokens()")
        );
        require(success, "Token purchase failed");
    }

    // Trimite sponsorizarea catre CrowdFunding
    function sendSponsorship() external onlyOwner {
        uint256 baseAmount = crowdFunding.totalFunded();
        uint256 sponsorship =
            (baseAmount * sponsorshipPercentage) / 100;

        require(
            token.balanceOf(address(this)) >= sponsorship,
            "Insufficient tokens for sponsorship"
        );

        token.transfer(address(crowdFunding), sponsorship);

        emit SponsorshipSent(sponsorship);
    }
}
