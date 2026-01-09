// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract CrowdFundingToken is ERC20, Ownable, ReentrancyGuard {
    uint256 public tokenPrice; // Wei per token
    uint256 public constant INITIAL_SUPPLY = 1_000_000 * 10**18;

    event TokensPurchased(address indexed buyer, uint256 ethAmount, uint256 tokensBought);
    event PriceUpdated(uint256 oldPrice, uint256 newPrice);
    event ETHWithdrawn(uint256 amount);

    constructor(uint256 _tokenPrice)
        ERC20("CrowdFundingToken", "CFT")
        Ownable(msg.sender)
    {
        require(_tokenPrice > 0, "Price must be > 0");
        tokenPrice = _tokenPrice;
        _mint(address(this), INITIAL_SUPPLY);
    }

    function buyTokens() external payable nonReentrant {
        require(msg.value > 0, "Must send ETH");

        uint256 tokensToBuy = (msg.value * 10**18) / tokenPrice;
        require(tokensToBuy > 0, "Amount too small");

        require(balanceOf(address(this)) >= tokensToBuy, "Not enough tokens");

        // TRANSFERUL LIPSEA
        _transfer(address(this), msg.sender, tokensToBuy);

        emit TokensPurchased(msg.sender, msg.value, tokensToBuy);
    }

    function setTokenPrice(uint256 _newPrice) external onlyOwner {
        require(_newPrice > 0, "Price must be > 0");
        emit PriceUpdated(tokenPrice, _newPrice);
        tokenPrice = _newPrice;
    }

    function withdrawETH(uint256 amount) external onlyOwner nonReentrant {
        require(amount > 0, "Amount must be > 0");
        require(address(this).balance >= amount, "Insufficient balance");

        (bool success, ) = owner().call{value: amount}("");
        require(success, "ETH transfer failed");
        emit ETHWithdrawn(amount);
    }


}