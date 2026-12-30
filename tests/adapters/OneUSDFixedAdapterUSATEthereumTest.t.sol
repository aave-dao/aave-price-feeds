// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {Test} from 'forge-std/Test.sol';
import {Create2Utils} from 'solidity-utils/contracts/utils/ScriptUtils.sol';

import {OneUSDFixedAdapter} from '../../src/contracts/misc-adapters/OneUSDFixedAdapter.sol';
import {CapAdaptersCodeEthereum} from '../../scripts/DeployEthereum.s.sol';

contract OneUSDFixedAdapterUSATEthereumTest is Test {
  address constant USAT_ONE_USD_ADAPTER = 0xD9428a9151946F7CCbDBb2Cb7809955373aDDa90;

  OneUSDFixedAdapter adapter;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), 26557080);
    adapter = OneUSDFixedAdapter(
      Create2Utils.create2Deploy('USAT', CapAdaptersCodeEthereum.oneUSDFixedAdapterCode())
    );
  }

  function test_address() external view {
    assertEq(address(adapter), USAT_ONE_USD_ADAPTER);
  }

  function test_latestAnswer() external view {
    assertEq(adapter.latestAnswer(), 1e8);
    assertEq(adapter.decimals(), 8);
    assertEq(adapter.description(), 'ONE USD');
  }
}
