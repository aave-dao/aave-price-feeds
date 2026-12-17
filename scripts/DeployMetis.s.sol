// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {MetisScript} from 'solidity-utils/contracts/utils/ScriptUtils.sol';
import {WindDownFixedPriceAdapters} from './WindDownFixedPriceAdapters.sol';

contract DeployWindDownAdaptersMetis is MetisScript {
  function run() external broadcast {
    WindDownFixedPriceAdapters.deployAll(block.chainid);
  }
}
