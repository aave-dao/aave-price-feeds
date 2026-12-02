// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import '../BaseTest.sol';
import {CLAdapterBaseTest} from '../CLAdapterBaseTest.sol';

import {SyrupUSDCPriceCapAdapter} from '../../src/contracts/lst-adapters/SyrupUSDCPriceCapAdapter.sol';
import {CapAdaptersCodeBase} from '../../scripts/DeployBase.s.sol';
import {CapAdaptersCodeEthereum} from '../../scripts/DeployEthereum.s.sol';
import {CapAdaptersCodeMonad} from '../../scripts/DeployMonad.s.sol';
import {CapAdaptersCodeArc} from '../../scripts/DeployArc.s.sol';
import {CapAdaptersCodeXLayer} from '../../scripts/DeployXLayer.s.sol';
import {MiscArc} from 'aave-address-book/MiscArc.sol';
import {AaveV3XLayer, AaveV3XLayerAssets} from 'aave-address-book/AaveV3XLayer.sol';

contract syrupUSDCEthereumTest is BaseTest {
  constructor()
    BaseTest(
      CapAdaptersCodeEthereum.syrupUSDCAdapterCode(),
      30,
      ForkParams({network: 'mainnet', blockNumber: 23531848}),
      'SyrupUSDC_Ethereum'
    )
  {}

  function _createAdapter(
    IPriceCapAdapter.CapAdapterParams memory capAdapterParams
  ) internal override returns (IPriceCapAdapter) {
    return new SyrupUSDCPriceCapAdapter(capAdapterParams);
  }
}

contract syrupUSDCBaseTest is CLAdapterBaseTest {
  constructor()
    CLAdapterBaseTest(
      CapAdaptersCodeBase.syrupUSDCAdapterCode(),
      30,
      ForkParams({network: 'base', blockNumber: 42659489}),
      'syrupUSDC_CL_Base'
    )
  {}

  function test_latestAnswerRetrospective() public pure override {
    // Because the base adapter (USDC SVR + Stable Capo adapter) was recently deployed, we cannot generate the report against it.
    // That said, the 30-day report was generated against the USDC SVR directly, without the Stable Capo adapter.
    assertTrue(true);
  }
}

/// forge-config: default.networks.network = "monad"
/// forge-config: default.fork_state_by_number = true
contract syrupUSDCMonadTest is CLAdapterBaseTest {
  constructor()
    CLAdapterBaseTest(
      CapAdaptersCodeMonad.syrupUSDCAdapterCode(),
      0,
      ForkParams({network: 'monad', blockNumber: 83587465}),
      'syrupUSDC_monad'
    )
  {}

  function setUp() public override {
    super.setUp();
    // syrupUSDC base is the USDC cap adapter, which itself reads the USDC SVR feed: deploy both, in order
    GovV3Helpers.deployDeterministic(
      CapAdaptersCodeMonad.scaledAdapterCode(CapAdaptersCodeMonad.USDC_SVR_USD_PRICE_FEED)
    );
    GovV3Helpers.deployDeterministic(CapAdaptersCodeMonad.USDCAdapterCode());
  }

  function test_latestAnswerRetrospective() public pure override {
    // cannot test due to newly deployed base/ratio feeds
    assertTrue(true);
  }
}

contract syrupUSDCArcTest is CLAdapterBaseTest {
  constructor()
    CLAdapterBaseTest(
      CapAdaptersCodeArc.syrupUSDCAdapterCode(),
      14,
      ForkParams({network: 'arc', blockNumber: 23680000}),
      'syrupUSDC_CL_Arc'
    )
  {}

  function test_arcParams() public {
    IPriceCapAdapter adapter = _createAdapter();

    assertEq(address(adapter.ACL_MANAGER()), MiscArc.ACL_MANAGER);
    assertEq(address(adapter.BASE_TO_USD_AGGREGATOR()), CapAdaptersCodeArc.USDC_SVR_CAPPED_ADAPTER);
    assertEq(adapter.RATIO_PROVIDER(), CapAdaptersCodeArc.SYRUPUSDC_USDC_EXCHANGE_RATE);
    assertEq(adapter.MINIMUM_SNAPSHOT_DELAY(), 7 days);
    assertEq(adapter.getMaxYearlyGrowthRatePercent(), 8_05);
    assertEq(adapter.decimals(), 8);

    int256 price = adapter.latestAnswer();
    assertGe(price, 1.18e8);
    assertLe(price, 1.19e8);
  }
}

contract syrupUSDCXLayerTest is CLAdapterBaseTest {
  constructor()
    CLAdapterBaseTest(
      CapAdaptersCodeXLayer.syrupUSDCAdapterCode(),
      14,
      ForkParams({network: 'xlayer', blockNumber: 77446468}),
      'syrupUSDC_CL_XLayer'
    )
  {}

  function test_xlayerParams() public {
    IPriceCapAdapter adapter = _createAdapter();

    assertEq(address(adapter.ACL_MANAGER()), address(AaveV3XLayer.ACL_MANAGER));
    assertEq(address(adapter.BASE_TO_USD_AGGREGATOR()), AaveV3XLayerAssets.USDC_ORACLE);
    assertEq(adapter.RATIO_PROVIDER(), 0x04c00259887Cc94764DF190c8D3663c765618204);
    assertEq(adapter.MINIMUM_SNAPSHOT_DELAY(), 7 days);
    assertEq(adapter.getMaxYearlyGrowthRatePercent(), 8_05);
    assertEq(adapter.getSnapshotRatio(), 1_193754836047506488);
    assertEq(adapter.getSnapshotTimestamp(), 1795030933);
    assertEq(adapter.decimals(), 8);

    int256 price = adapter.latestAnswer();
    assertGe(price, 1.19e8);
    assertLe(price, 1.2e8);
  }
}
