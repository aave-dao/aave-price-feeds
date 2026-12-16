// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {Test} from 'forge-std/Test.sol';
import {FixedPriceAdapter} from '../src/contracts/misc-adapters/FixedPriceAdapter.sol';
import {WindDownFixedPriceAdapters} from '../scripts/WindDownFixedPriceAdapters.sol';

contract WindDownFixedPriceAdaptersTest is Test {
  function test_scroll() public {
    vm.createSelectFork(vm.rpcUrl('scroll'), 36793343);
    _deployAndCheck(WindDownFixedPriceAdapters.SCROLL);
  }

  function test_metis() public {
    vm.createSelectFork(vm.rpcUrl('metis'), 23530783);
    _deployAndCheck(WindDownFixedPriceAdapters.METIS);
  }

  function test_zksync() public {
    vm.createSelectFork(vm.rpcUrl('zksync'), 73380906);
    _deployAndCheck(WindDownFixedPriceAdapters.ZKSYNC);
  }

  function test_soneium() public {
    vm.createSelectFork(vm.rpcUrl('soneium'), 32139103);
    _deployAndCheck(WindDownFixedPriceAdapters.SONEIUM);
  }

  function _deployAndCheck(uint256 chain) internal {
    WindDownFixedPriceAdapters.Spec[] memory specs = WindDownFixedPriceAdapters.specs(chain);
    address[] memory deployed = WindDownFixedPriceAdapters.deployAll(chain);
    assertEq(deployed.length, specs.length);
    for (uint256 i; i < specs.length; i++) {
      FixedPriceAdapter adapter = FixedPriceAdapter(deployed[i]);
      assertEq(address(adapter), WindDownFixedPriceAdapters.predict(specs[i]));
      assertEq(adapter.latestAnswer(), int256(specs[i].price));
      assertEq(adapter.decimals(), 8);
      assertEq(address(adapter.ACL_MANAGER()), specs[i].acl);
      assertEq(adapter.description(), string.concat('Fixed ', specs[i].symbol, '/USD'));
      emit log_named_address(specs[i].symbol, address(adapter));
    }
  }
}
