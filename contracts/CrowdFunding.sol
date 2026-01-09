// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract CrowdFunding is Ownable {
    enum State { Unfunded, Prefunded, Funded }
    State public state;

    IERC20 public token;
    uint256 public fundingGoal;
    uint256 public totalFunded;

    mapping(address => uint256) public contributions;

    event Deposited(address indexed contributor, uint256 amount);
    event Withdrawn(address indexed contributor, uint256 amount);
    event StateChanged(State newState);

    constructor(address _tokenAddress, uint256 _fundingGoal)
        Ownable(msg.sender)
    {
        require(_fundingGoal > 0, "Goal must be > 0");
        token = IERC20(_tokenAddress);
        fundingGoal = _fundingGoal;
        state = State.Unfunded;
    }

    function deposit(uint256 amount) public virtual {
        require(state == State.Unfunded, "Funding closed");
        require(amount > 0, "Amount must be > 0");

        require(
            token.transferFrom(msg.sender, address(this), amount),
            "Token transfer failed"
        );

        contributions[msg.sender] += amount;
        totalFunded += amount;

        emit Deposited(msg.sender, amount);

        if (totalFunded >= fundingGoal) {
            state = State.Prefunded;
            emit StateChanged(state);
        }
    }

    function withdraw(uint256 amount) public {
        require(state == State.Unfunded, "Withdrawals disabled");
        require(amount > 0, "Amount must be > 0");
        require(contributions[msg.sender] >= amount, "Insufficient contribution");

        contributions[msg.sender] -= amount;
        totalFunded -= amount;
        token.transfer(msg.sender, amount);

        emit Withdrawn(msg.sender, amount);
    }

    function markFunded() public virtual onlyOwner {
        require(state == State.Prefunded, "Not prefunded");
        state = State.Funded;
        emit StateChanged(state);
    }
}