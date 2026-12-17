// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {Test} from 'forge-std/Test.sol';
import {GovV3Helpers} from 'aave-helpers/GovV3Helpers.sol';

import {OneUSDFixedAdapter} from '../../src/contracts/misc-adapters/OneUSDFixedAdapter.sol';
import {CapAdaptersCodeTempo} from '../../scripts/DeployTempo.s.sol';

contract OneUSDFixedAdapterTempoTest is Test {
  address constant ONE_USD_FIXED_ADAPTER = 0xCcE4d712CA51098e89F26f79F114132942DE9134;

  OneUSDFixedAdapter adapter;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('tempo'), 54259000);
    adapter = OneUSDFixedAdapter(
      GovV3Helpers.deployDeterministic(CapAdaptersCodeTempo.oneUSDFixedAdapterCode())
    );
  }

  function test_address() external view {
    assertEq(address(adapter), ONE_USD_FIXED_ADAPTER);
    assertEq(
      GovV3Helpers.predictDeterministicAddress(CapAdaptersCodeTempo.oneUSDFixedAdapterCode()),
      ONE_USD_FIXED_ADAPTER
    );
  }

  function test_latestAnswer() external view {
    assertEq(adapter.latestAnswer(), 1e8);
    assertEq(adapter.decimals(), 8);
    assertEq(adapter.description(), 'ONE USD');
  }
}
