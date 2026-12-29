// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import '../BaseTest.sol';
import {CLAdapterBaseTest} from '../CLAdapterBaseTest.sol';

import {SyrupUSDGPriceCapAdapter} from '../../src/contracts/lst-adapters/SyrupUSDGPriceCapAdapter.sol';
import {CapAdaptersCodeEthereum, AaveV3EthereumAssets} from '../../scripts/DeployEthereum.s.sol';
import {CapAdaptersCodeArbitrum} from '../../scripts/DeployArbitrum.s.sol';
import {AaveV3Arbitrum} from 'aave-address-book/AaveV3Arbitrum.sol';

contract syrupUSDGEthereumTest is BaseTest {
  constructor()
    BaseTest(
      CapAdaptersCodeEthereum.syrupUSDGAdapterCode(),
      30,
      ForkParams({network: 'mainnet', blockNumber: 25594919}),
      'SyrupUSDG_Ethereum'
    )
  {}

  function setUp() public override {
    super.setUp();
    // the base feed is the USDG cap adapter, deployed more recently than the retrospective range
    vm.makePersistent(AaveV3EthereumAssets.USDG_ORACLE);
  }

  function _createAdapter(
    IPriceCapAdapter.CapAdapterParams memory capAdapterParams
  ) internal override returns (IPriceCapAdapter) {
    return new SyrupUSDGPriceCapAdapter(capAdapterParams);
  }
}

contract syrupUSDGArbitrumTest is CLAdapterBaseTest {
  // https://arbiscan.io/address/0xf6bDD632625425cE368Bb19Af5A01C3C0344EB1D
  address internal constant EXPECTED_BASE_FEED = 0xf6bDD632625425cE368Bb19Af5A01C3C0344EB1D;
  // https://arbiscan.io/address/0x6b1aBf37cFB16deedD27D7C23168e7dF4feD8AFF
  address internal constant EXPECTED_RATIO_PROVIDER = 0x6b1aBf37cFB16deedD27D7C23168e7dF4feD8AFF;
  uint48 internal constant EXPECTED_MINIMUM_SNAPSHOT_DELAY = 7 days;
  uint256 internal constant EXPECTED_MAX_YEARLY_GROWTH_PERCENT = 8_45;
  uint256 internal constant EXPECTED_SNAPSHOT_RATIO = 1_019635407322790450;
  uint256 internal constant EXPECTED_SNAPSHOT_TIMESTAMP = 1795104631;
  int256 internal constant EXPECTED_MIN_PRICE = 1.02e8;
  int256 internal constant EXPECTED_MAX_PRICE = 1.03e8;

  constructor()
    CLAdapterBaseTest(
      CapAdaptersCodeArbitrum.syrupUSDGAdapterCode(),
      14,
      ForkParams({network: 'arbitrum', blockNumber: 528216026}),
      'syrupUSDG_CL_Arbitrum'
    )
  {}

  function test_arbitrumParams() public {
    IPriceCapAdapter adapter = _createAdapter();

    assertEq(address(adapter.ACL_MANAGER()), address(AaveV3Arbitrum.ACL_MANAGER));
    assertEq(address(adapter.BASE_TO_USD_AGGREGATOR()), EXPECTED_BASE_FEED);
    assertEq(adapter.RATIO_PROVIDER(), EXPECTED_RATIO_PROVIDER);
    assertEq(adapter.MINIMUM_SNAPSHOT_DELAY(), EXPECTED_MINIMUM_SNAPSHOT_DELAY);
    assertEq(adapter.getMaxYearlyGrowthRatePercent(), EXPECTED_MAX_YEARLY_GROWTH_PERCENT);
    assertEq(adapter.getSnapshotRatio(), EXPECTED_SNAPSHOT_RATIO);
    assertEq(adapter.getSnapshotTimestamp(), EXPECTED_SNAPSHOT_TIMESTAMP);
    assertEq(adapter.decimals(), 8);

    int256 price = adapter.latestAnswer();
    assertGe(price, EXPECTED_MIN_PRICE);
    assertLe(price, EXPECTED_MAX_PRICE);
  }
}
