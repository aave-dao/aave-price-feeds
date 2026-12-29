// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {GovV3Helpers} from 'aave-helpers/GovV3Helpers.sol';
import {TempoScript} from 'solidity-utils/contracts/utils/ScriptUtils.sol';

import {OneUSDFixedAdapter} from '../src/contracts/misc-adapters/OneUSDFixedAdapter.sol';

library CapAdaptersCodeTempo {
  function oneUSDFixedAdapterCode() internal pure returns (bytes memory) {
    return abi.encodePacked(type(OneUSDFixedAdapter).creationCode);
  }
}

contract DeployOneUSDFixedAdapterTempo is TempoScript {
  function run() external broadcast {
    GovV3Helpers.deployDeterministic(CapAdaptersCodeTempo.oneUSDFixedAdapterCode());
  }
}
