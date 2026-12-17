// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {Test} from 'forge-std/Test.sol';
import {ChainIds} from 'solidity-utils/contracts/utils/ChainHelpers.sol';
import {FixedPriceAdapter} from '../src/contracts/misc-adapters/FixedPriceAdapter.sol';
import {WindDownFixedPriceAdapters} from '../scripts/WindDownFixedPriceAdapters.sol';

contract WindDownFixedPriceAdaptersTest is Test {
  function test_scroll() public {
    vm.createSelectFork(vm.rpcUrl('scroll'), 36793343);
    _deployAndCheck(ChainIds.SCROLL);
  }

  function test_metis() public {
    vm.createSelectFork(vm.rpcUrl('metis'), 23530783);
    _deployAndCheck(ChainIds.METIS);
  }

  function test_zksync() public {
    vm.createSelectFork(vm.rpcUrl('zksync'), 73380906);
    _deployAndCheck(ChainIds.ZKSYNC);
  }

  function test_soneium() public {
    vm.createSelectFork(vm.rpcUrl('soneium'), 32139103);
    _deployAndCheck(ChainIds.SONEIUM);
  }

  function test_scrollDeployed() public {
    vm.createSelectFork(vm.rpcUrl('scroll'), 36836804);
    _checkDeployed(ChainIds.SCROLL);
  }

  function test_metisDeployed() public {
    vm.createSelectFork(vm.rpcUrl('metis'), 23536673);
    _checkDeployed(ChainIds.METIS);
  }

  function test_zksyncDeployed() public {
    vm.createSelectFork(vm.rpcUrl('zksync'), 73391133);
    _checkDeployed(ChainIds.ZKSYNC);
  }

  function test_soneiumDeployed() public {
    vm.createSelectFork(vm.rpcUrl('soneium'), 32182563);
    _checkDeployed(ChainIds.SONEIUM);
  }

  function _deployAndCheck(uint256 chain) internal {
    WindDownFixedPriceAdapters.Spec[] memory specs = WindDownFixedPriceAdapters.specs(chain);
    address[] memory deployed = WindDownFixedPriceAdapters.deployAll(chain);
    assertEq(deployed.length, specs.length);
    for (uint256 i; i < specs.length; i++) {
      assertEq(deployed[i], WindDownFixedPriceAdapters.predict(specs[i]));
      _check(deployed[i], specs[i]);
      emit log_named_address(specs[i].symbol, deployed[i]);
    }
  }

  /// @dev The adapters already deployed onchain, read at a later block without deploying
  function _checkDeployed(uint256 chain) internal view {
    WindDownFixedPriceAdapters.Spec[] memory specs = WindDownFixedPriceAdapters.specs(chain);
    for (uint256 i; i < specs.length; i++) {
      address adapter = WindDownFixedPriceAdapters.predict(specs[i]);
      assertGt(adapter.code.length, 0, specs[i].symbol);
      _check(adapter, specs[i]);
    }
  }

  function _check(address deployed, WindDownFixedPriceAdapters.Spec memory spec) internal view {
    FixedPriceAdapter adapter = FixedPriceAdapter(deployed);
    assertEq(adapter.latestAnswer(), int256(spec.price));
    assertEq(adapter.decimals(), 8);
    assertEq(address(adapter.ACL_MANAGER()), spec.acl);
    assertEq(adapter.description(), string.concat('Fixed ', spec.symbol, '/USD'));
  }
}
