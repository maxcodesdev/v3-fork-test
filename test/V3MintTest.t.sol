// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";

interface IERC20 {
    function balanceOf(address) external view returns (uint256);
    function approve(address, uint256) external returns (bool);
    function transfer(address, uint256) external returns (bool);
    function decimals() external view returns (uint8);
}

interface INonfungiblePositionManager {
    struct MintParams {
        address token0;
        address token1;
        uint24 fee;
        int24 tickLower;
        int24 tickUpper;
        uint256 amount0Desired;
        uint256 amount1Desired;
        uint256 amount0Min;
        uint256 amount1Min;
        address recipient;
        uint256 deadline;
    }

    function mint(MintParams calldata params)
        external
        payable
        returns (uint256 tokenId, uint128 liquidity, uint256 amount0, uint256 amount1);
}

interface IUniswapV3Pool {
    function slot0()
        external
        view
        returns (
            uint160 sqrtPriceX96,
            int24 tick,
            uint16 observationIndex,
            uint16 observationCardinality,
            uint16 observationCardinalityNext,
            uint8 feeProtocol,
            bool unlocked
        );
}

contract V3MintTest is Test {
    address constant USDC = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;
    address constant WETH = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2;
    address constant POSITION_MANAGER = 0xC36442b4a4522E871399CD717aBDD847Ab11FE88;
    address constant USDC_WETH_POOL_500 = 0x88e6A0c2dDD26FEEb64F039a2c41296FcB3f5640; // 0.05% fee tier

    address constant USDC_WHALE = 0x55FE002aefF02F77364de339a1292923A15844B8;
    address constant WETH_WHALE = 0x57757E3D981446D585Af0D9Ae4d7DF6D64647806;

    function setUp() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"));
    }

    function test_MintV3Position() public {
        // Read current pool state
        (uint160 sqrtPriceX96, int24 currentTick,,,,,) = IUniswapV3Pool(USDC_WETH_POOL_500).slot0();
        console2.log("Current tick:", currentTick);

        // Define a tight range around the current tick
        // Tick spacing for the 0.05% fee tier is 10
        int24 tickSpacing = 10;
        int24 tickLower = (currentTick / tickSpacing - 100) * tickSpacing;
        int24 tickUpper = (currentTick / tickSpacing + 100) * tickSpacing;

        console2.log("Range tickLower:", tickLower);
        console2.log("Range tickUpper:", tickUpper);

        // Acquire some tokens to provide
        vm.prank(USDC_WHALE);
        IERC20(USDC).transfer(address(this), 10_000 * 10 ** 6); // 10,000 USDC

        vm.prank(WETH_WHALE);
        IERC20(WETH).transfer(address(this), 3 * 10 ** 18); // 3 WETH

        // Approve the position manager
        IERC20(USDC).approve(POSITION_MANAGER, type(uint256).max);
        IERC20(WETH).approve(POSITION_MANAGER, type(uint256).max);

        // Mint the position
        INonfungiblePositionManager.MintParams memory params = INonfungiblePositionManager.MintParams({
            token0: USDC,
            token1: WETH,
            fee: 500, // 0.05%
            tickLower: tickLower,
            tickUpper: tickUpper,
            amount0Desired: 10_000 * 10 ** 6,
            amount1Desired: 3 * 10 ** 18,
            amount0Min: 0,
            amount1Min: 0,
            recipient: address(this),
            deadline: block.timestamp + 1 hours
        });

        (uint256 tokenId, uint128 liquidity, uint256 amount0, uint256 amount1) =
            INonfungiblePositionManager(POSITION_MANAGER).mint(params);

        console2.log("Minted position:");
        console2.log("  tokenId:", tokenId);
        console2.log("  liquidity:", uint256(liquidity));
        console2.log("  amount0 (USDC):", amount0);
        console2.log("  amount1 (WETH):", amount1);

        assertGt(tokenId, 0);
        assertGt(liquidity, 0);
    }
}
