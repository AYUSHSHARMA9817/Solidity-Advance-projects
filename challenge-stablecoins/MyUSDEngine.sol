// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./MyUSD.sol";
import "./Oracle.sol";
import "./MyUSDStaking.sol";

error Engine__InvalidAmount();
error Engine__UnsafePositionRatio();
error Engine__NotLiquidatable();
error Engine__InvalidBorrowRate();
error Engine__NotRateController();
error Engine__InsufficientCollateral();
error Engine__TransferFailed();

contract MyUSDEngine is Ownable {
    uint256 private constant COLLATERAL_RATIO = 150; // 150% collateralization required
    uint256 private constant LIQUIDATOR_REWARD = 10; // 10% reward for liquidators
    uint256 private constant SECONDS_PER_YEAR = 365 days;
    uint256 private constant PRECISION = 1e18;

    MyUSD private i_myUSD;
    Oracle private i_oracle;
    MyUSDStaking private i_staking;
    address private i_rateController;

    uint256 public borrowRate; // Annual interest rate for borrowers in basis points (1% = 100)

    // Total debt shares in the pool
    uint256 public totalDebtShares;

    // Exchange rate between debt shares and MyUSD (1e18 precision)
    uint256 public debtExchangeRate;
    uint256 public lastUpdateTime;

    mapping(address => uint256) public s_userCollateral;
    mapping(address => uint256) public s_userDebtShares;

    event CollateralAdded(address indexed user, uint256 indexed amount, uint256 price);
    event CollateralWithdrawn(address indexed withdrawer, uint256 indexed amount, uint256 price);
    event BorrowRateUpdated(uint256 newRate);
    event DebtSharesMinted(address indexed user, uint256 amount, uint256 shares);
    event DebtSharesBurned(address indexed user, uint256 amount, uint256 shares);
    event Liquidation(
        address indexed user,
        address indexed liquidator,
        uint256 amountForLiquidator,
        uint256 liquidatedUserDebt,
        uint256 price
    );

    modifier onlyRateController() {
        if (msg.sender != i_rateController) revert Engine__NotRateController();
        _;
    }

    constructor(
        address _oracle,
        address _myUSDAddress,
        address _stakingAddress,
        address _rateController
    ) Ownable(msg.sender) {
        i_oracle = Oracle(_oracle);
        i_myUSD = MyUSD(_myUSDAddress);
        i_staking = MyUSDStaking(_stakingAddress);
        i_rateController = _rateController;
        lastUpdateTime = block.timestamp;
        debtExchangeRate = PRECISION; // 1:1 initially
    }

    // Checkpoint 2: Depositing Collateral & Understanding Value
    function addCollateral() public payable {
        if(msg.value == 0){
            revert Engine__InvalidAmount();
        }
        s_userCollateral[msg.sender] += msg.value;
        emit CollateralAdded(msg.sender, msg.value, i_oracle.getETHMyUSDPrice());
    }

    function calculateCollateralValue(address user) public view returns (uint256) {
        uint256 collateral = s_userCollateral[user];
        uint256 price = i_oracle.getETHMyUSDPrice();
        uint256 value = (collateral * price)/PRECISION;
        return value;
    }

    // Checkpoint 3: Interest Calculation System
    function _getCurrentExchangeRate() internal view returns (uint256) {
        if(totalDebtShares == 0) return debtExchangeRate;
        uint256 time = block.timestamp - lastUpdateTime;
        if(time == 0 || borrowRate == 0) return debtExchangeRate;
        uint256 totaldebt = (totalDebtShares * debtExchangeRate) / PRECISION;
        uint256 interest = (totaldebt * borrowRate * time)/ (SECONDS_PER_YEAR * 10000);
        return debtExchangeRate + (interest * PRECISION) / totalDebtShares;
    }

    function _accrueInterest() internal {
        debtExchangeRate = _getCurrentExchangeRate();
        lastUpdateTime = block.timestamp;
    }

    function _getMyUSDToShares(uint256 amount) internal view returns (uint256) {
        uint256 rate = _getCurrentExchangeRate();
        return (amount * PRECISION) / rate;
    }

    // Checkpoint 4: Minting MyUSD & Position Health
    function getCurrentDebtValue(address user) public view returns (uint256) {
        if(s_userDebtShares[user] == 0) return 0;
        uint256 currentrate = _getCurrentExchangeRate();
        uint256 lastdebt = s_userDebtShares[user];
        uint256 currentDebt = (lastdebt * currentrate)/PRECISION;
        return currentDebt;
    }

    function calculatePositionRatio(address user) public view returns (uint256) {
        uint256 currentdebt = getCurrentDebtValue(user);
        if(currentdebt == 0) return type(uint256).max;
        uint256 totalcollateral = calculateCollateralValue(user);
        uint256 ratio = (totalcollateral * PRECISION)/currentdebt;
        return ratio;
    }

    function _validatePosition(address user) internal view {
        uint256 curRatio = calculatePositionRatio(user);
        if((curRatio * 100) < (COLLATERAL_RATIO * PRECISION)){
            revert Engine__UnsafePositionRatio();
        }
    }

    function mintMyUSD(uint256 mintAmount) public {
        if(mintAmount == 0){
            revert Engine__InvalidAmount();
        }
        uint256 shares = _getMyUSDToShares(mintAmount);
        s_userDebtShares[msg.sender] += shares;
        totalDebtShares += shares;
        _validatePosition(msg.sender);
        i_myUSD.mintTo(msg.sender, mintAmount);
        emit DebtSharesMinted(msg.sender, mintAmount, shares);
    }

    // Checkpoint 5: Accruing Interest & Managing Borrow Rates
    function setBorrowRate(uint256 newRate) external onlyRateController {
        if(newRate < i_staking.savingsRate()){
            revert Engine__InvalidBorrowRate();
        }
        _accrueInterest();
        borrowRate = newRate;
        emit BorrowRateUpdated(newRate);
    }

    // Checkpoint 6: Repaying Debt & Withdrawing Collateral
    function repayUpTo(uint256 amount) public {
        if(amount == 0 || i_myUSD.balanceOf(msg.sender) < amount){
            revert MyUSD__InsufficientBalance();
        }
        if(i_myUSD.allowance(msg.sender, address(this)) < amount){
            revert MyUSD__InsufficientAllowance();
        }
        uint256 shares = _getMyUSDToShares(amount);
        if(shares > s_userDebtShares[msg.sender]){
            shares = s_userDebtShares[msg.sender];
            amount = getCurrentDebtValue(msg.sender);
        }
        s_userDebtShares[msg.sender] -= shares;
        totalDebtShares -= shares;
        i_myUSD.burnFrom(msg.sender, amount);
        emit DebtSharesBurned(msg.sender, amount, shares);
    }

    function withdrawCollateral(uint256 amount) external {
        if(amount == 0) revert Engine__InvalidAmount();
        if(amount < s_userCollateral[msg.sender]) revert Engine__InsufficientCollateral();
        s_userCollateral[msg.sender] -= amount;
        if(s_userDebtShares[msg.sender] > 0) {
            _validatePosition(msg.sender);
        }
        payable(msg.sender).transfer(amount);
        emit CollateralWithdrawn(msg.sender, amount, i_oracle.getETHMyUSDPrice());
    }

    // Checkpoint 7: Liquidation - Enforcing System Stability
    function isLiquidatable(address user) public view returns (bool) {
        uint256 ratio = calculatePositionRatio(user);
        if((ratio * 100) < COLLATERAL_RATIO * PRECISION) return true;
        return false;
    }

    function liquidate(address user) external {
        if(!isLiquidatable(user)){
            revert Engine__NotLiquidatable();
        }
        uint256 userdebt = getCurrentDebtValue(user);
        uint256 usercollateral = s_userCollateral[user];
        uint256 collateralvalue = calculateCollateralValue(user);
        if(i_myUSD.balanceOf(msg.sender) < userdebt){
            revert MyUSD__InsufficientBalance();
        }
        if(i_myUSD.allowance(msg.sender, address(this)) < userdebt){
            revert MyUSD__InsufficientAllowance();
        }
        i_myUSD.burnFrom(msg.sender, userdebt);
        totalDebtShares -= s_userDebtShares[msg.sender];
        s_userDebtShares[msg.sender] = 0;
        uint256 baseamount = (userdebt * usercollateral) / collateralvalue;
        uint256 reward = (baseamount * LIQUIDATOR_REWARD) / 100;
        uint256 totalamount = baseamount + reward;
        if(totalamount > collateralvalue){
            totalamount = collateralvalue;
        }
        s_userCollateral[user] -= totalamount;
        (bool success , ) = msg.sender.call{value : totalamount}("");
        if(!success){
            revert Engine__TransferFailed();
        }
        emit Liquidation(user, msg.sender, totalamount, userdebt, i_oracle.getETHMyUSDPrice());
    }
}
