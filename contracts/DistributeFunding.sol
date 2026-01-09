// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract DistributeFunding is Ownable {
    IERC20 public token;
    uint256 public totalAmount;
    bool public distributionEnabled;

    struct Beneficiary {
        address account;
        uint256 weight; // procent din 100
        bool claimed;
    }

    Beneficiary[] public beneficiaries;

    event BeneficiaryAdded(address beneficiary, uint256 weight);
    event FundsReceived(uint256 amount);
    event FundsDistributed(address beneficiary, uint256 amount);

    constructor(address _tokenAddress) Ownable(msg.sender) {
        token = IERC20(_tokenAddress);
    }

    // Adaugare beneficiar cu pondere (% din 100)
    function addBeneficiary(address _beneficiary, uint256 _weight)
        external
        onlyOwner
    {
        require(_beneficiary != address(0), "Invalid address");
        require(_weight > 0 && _weight <= 100, "Invalid weight");

        beneficiaries.push(
            Beneficiary({
                account: _beneficiary,
                weight: _weight,
                claimed: false
            })
        );

        emit BeneficiaryAdded(_beneficiary, _weight);
    }

    // Primire fonduri de la CrowdFunding
    function receiveFunds(uint256 amount) external {
        require(!distributionEnabled, "Distribution already enabled");
        require(amount > 0, "Amount must be > 0");

        token.transferFrom(msg.sender, address(this), amount);
        totalAmount = amount;

        emit FundsReceived(amount);
    }

    // Activare distributie (doar owner)
    function enableDistribution() external onlyOwner {
        distributionEnabled = true;
    }

    // Fiecare beneficiar isi retrage o singura data partea
    function claimFunds() external {
        require(distributionEnabled, "Distribution not enabled");

        for (uint256 i = 0; i < beneficiaries.length; i++) {
            Beneficiary storage b = beneficiaries[i];

            if (b.account == msg.sender && !b.claimed) {
                uint256 amount =
                    (totalAmount * b.weight) / 100;

                b.claimed = true;
                token.transfer(msg.sender, amount);

                emit FundsDistributed(msg.sender, amount);
                return;
            }
        }

        revert("Not a beneficiary or already claimed");
    }
}
