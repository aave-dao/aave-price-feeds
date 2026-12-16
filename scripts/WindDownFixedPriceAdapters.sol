// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/GovV3Helpers.sol';
import {FixedPriceAdapter} from '../src/contracts/misc-adapters/FixedPriceAdapter.sol';
import {AaveV3Metis} from 'aave-address-book/AaveV3Metis.sol';
import {AaveV3Scroll} from 'aave-address-book/AaveV3Scroll.sol';
import {AaveV3Soneium} from 'aave-address-book/AaveV3Soneium.sol';
import {AaveV3ZkSync} from 'aave-address-book/AaveV3ZkSync.sol';

/// Fixed USD prices (8 decimals) for the wind-down of the Aave V3 Scroll, Metis, zkSync and Soneium markets.
/// Prices follow the Specification of https://governance.aave.com/t/26742, revised on 16 December 2026.
library WindDownFixedPriceAdapters {
  struct Spec {
    string symbol;
    uint256 price;
    address acl;
  }

  uint256 internal constant SCROLL = 534352;
  uint256 internal constant METIS = 1088;
  uint256 internal constant ZKSYNC = 324;
  uint256 internal constant SONEIUM = 1868;

  function specs(uint256 chain) internal pure returns (Spec[] memory result) {
    if (chain == SCROLL) {
      address acl = address(AaveV3Scroll.ACL_MANAGER);
      result = new Spec[](4);
      result[0] = Spec('WETH', 136_303_000_000, acl); // $1,363.03
      result[1] = Spec('USDC', 100_000_000, acl); // $1.00
      result[2] = Spec('wstETH', 170_644_000_000, acl); // $1,706.44
      result[3] = Spec('weETH', 151_379_000_000, acl); // $1,513.79
      return result;
    }
    if (chain == METIS) {
      address acl = address(AaveV3Metis.ACL_MANAGER);
      result = new Spec[](5);
      result[0] = Spec('m.DAI', 100_000_000, acl); // $1.00
      result[1] = Spec('METIS', 154_400_000, acl); // $1.5440
      result[2] = Spec('m.USDC', 100_000_000, acl); // $1.00
      result[3] = Spec('m.USDT', 100_000_000, acl); // $1.00
      result[4] = Spec('WETH', 136_701_000_000, acl); // $1,367.01
      return result;
    }
    if (chain == ZKSYNC) {
      address acl = address(AaveV3ZkSync.ACL_MANAGER);
      result = new Spec[](8);
      result[0] = Spec('USDC', 100_000_000, acl); // $1.00
      result[1] = Spec('USDT', 100_000_000, acl); // $1.00
      result[2] = Spec('WETH', 136_967_000_000, acl); // $1,369.67
      result[3] = Spec('wstETH', 171_476_000_000, acl); // $1,714.76
      result[4] = Spec('ZK', 549_800, acl); // $0.005498
      result[5] = Spec('weETH', 152_115_000_000, acl); // $1,521.15
      result[6] = Spec('sUSDe', 126_360_000, acl); // $1.2636
      result[7] = Spec('wrsETH', 148_848_000_000, acl); // $1,488.48
      return result;
    }
    if (chain == SONEIUM) {
      address acl = address(AaveV3Soneium.ACL_MANAGER);
      result = new Spec[](3);
      result[0] = Spec('WETH', 136_880_000_000, acl); // $1,368.80
      result[1] = Spec('USDC.e', 100_000_000, acl); // $1.00
      result[2] = Spec('USDT', 100_000_000, acl); // $1.00
      return result;
    }
    revert('UNSUPPORTED_CHAIN');
  }

  function args(Spec memory s) internal pure returns (bytes memory) {
    return abi.encode(s.acl, uint8(8), int256(s.price), string.concat('Fixed ', s.symbol, '/USD'));
  }

  function code(Spec memory s) internal pure returns (bytes memory) {
    return abi.encodePacked(type(FixedPriceAdapter).creationCode, args(s));
  }

  function predict(Spec memory s) internal pure returns (address) {
    return GovV3Helpers.predictDeterministicAddress(code(s));
  }

  function deploy(Spec memory s) internal returns (address) {
    return GovV3Helpers.deployDeterministic(code(s));
  }

  function deployAll(uint256 chain) internal returns (address[] memory deployed) {
    Spec[] memory s = specs(chain);
    deployed = new address[](s.length);
    for (uint256 i; i < s.length; i++) deployed[i] = deploy(s[i]);
  }
}
