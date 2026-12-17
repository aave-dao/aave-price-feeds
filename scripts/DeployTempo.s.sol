// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/GovV3Helpers.sol';
import {WithChainIdValidation} from 'solidity-utils/contracts/utils/ScriptUtils.sol';

import {OneUSDFixedAdapter} from '../src/contracts/misc-adapters/OneUSDFixedAdapter.sol';

library CapAdaptersCodeTempo {
  function oneUSDFixedAdapterCode() internal pure returns (bytes memory) {
    return abi.encodePacked(type(OneUSDFixedAdapter).creationCode);
  }
}

// the pinned solidity-utils predates TempoScript
abstract contract TempoScript is WithChainIdValidation {
  constructor() WithChainIdValidation(4217) {}
}

contract DeployOneUSDFixedAdapterTempo is TempoScript {
  function run() external broadcast {
    GovV3Helpers.deployDeterministic(CapAdaptersCodeTempo.oneUSDFixedAdapterCode());
  }
}
