// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.19;

import {Test} from 'forge-std/Test.sol';
import {IERC4626} from 'forge-std/interfaces/IERC4626.sol';
import {IACLManager, IPriceCapAdapter} from '../../src/interfaces/IPriceCapAdapter.sol';
import {SUSDePriceCapAdapter} from '../../src/contracts/lst-adapters/SUSDePriceCapAdapter.sol';
import {ACLManagerMock} from './mocks/ACLManagerMock.sol';
import {ChainlinkAggregatorMock} from './mocks/ChainlinkAggregatorMock.sol';

contract SUSDePriceCapAdapterUnitTest is Test {
  uint104 internal constant SNAPSHOT_RATIO = 1.05e18;

  address internal vault = makeAddr('sUSDe');
  ChainlinkAggregatorMock internal usdeFeed;
  SUSDePriceCapAdapter internal adapter;

  function setUp() public {
    // Test at the snapshot timestamp so the cap is exactly SNAPSHOT_RATIO.
    skip(365 days);
    usdeFeed = new ChainlinkAggregatorMock(0.99e8);
    adapter = new SUSDePriceCapAdapter(
      IPriceCapAdapter.CapAdapterParams({
        aclManager: IACLManager(address(new ACLManagerMock(address(1), address(2)))),
        baseAggregatorAddress: address(usdeFeed),
        ratioProviderAddress: vault,
        pairDescription: 'Capped sUSDe / USDe / USD',
        minimumSnapshotDelay: 0,
        priceCapParams: IPriceCapAdapter.PriceCapUpdateParams({
          snapshotRatio: SNAPSHOT_RATIO,
          snapshotTimestamp: uint48(block.timestamp),
          maxYearlyRatioGrowthPercent: 10_00
        })
      })
    );
  }

  function test_oneShareAboveCap() public {
    _mockAssetsPerShare(1.10e18);

    assertEq(adapter.getRatio(), 1.10e18);
    assertEq(adapter.decimals(), 8);
    // 0.99 USD per USDe times the capped 1.05 USDe per sUSDe.
    assertEq(adapter.latestAnswer(), 1.0395e8);
  }

  function test_capBoundary() public {
    // The price at the cap is exact, so one wei below it rounds down by one feed unit.
    _mockAssetsPerShare(SNAPSHOT_RATIO - 1);
    assertFalse(adapter.isCapped());
    assertEq(adapter.latestAnswer(), 1.0395e8 - 1);

    _mockAssetsPerShare(SNAPSHOT_RATIO);
    assertFalse(adapter.isCapped());
    assertEq(adapter.latestAnswer(), 1.0395e8);

    // One wei above the cap rounds to the same price even uncapped. Check the flag too.
    _mockAssetsPerShare(SNAPSHOT_RATIO + 1);
    assertTrue(adapter.isCapped());
    assertEq(adapter.latestAnswer(), 1.0395e8);
  }

  function test_fuzz_pricePerShare(uint256 assets, uint256 basePrice) public {
    assets = bound(assets, 0.5e18, 2e18);
    basePrice = bound(basePrice, 0.5e8, 2e8);
    _mockAssetsPerShare(assets);
    // The feed price is bounded to 2e8, well within int256.
    // forge-lint: disable-next-line(unsafe-typecast)
    usdeFeed.setLatestAnswer(int256(basePrice));

    uint256 cappedAssets = assets > SNAPSHOT_RATIO ? SNAPSHOT_RATIO : assets;
    // The vault conversion is bounded to 2e18, well within int256.
    // forge-lint: disable-next-line(unsafe-typecast)
    assertEq(adapter.getRatio(), int256(assets));
    assertEq(adapter.isCapped(), assets > SNAPSHOT_RATIO);
    assertEq(adapter.latestAnswer(), int256((basePrice * cappedAssets) / 1e18));
  }

  function _mockAssetsPerShare(uint256 assets) internal {
    vm.mockCall(vault, abi.encodeCall(IERC4626.convertToAssets, (1e18)), abi.encode(assets));
  }
}
