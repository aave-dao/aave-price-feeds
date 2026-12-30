// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {SoneiumScript} from 'solidity-utils/contracts/utils/ScriptUtils.sol';
import {WindDownFixedPriceAdapters} from './WindDownFixedPriceAdapters.sol';

contract DeployWindDownAdaptersSoneium is SoneiumScript {
  function run() external broadcast {
    WindDownFixedPriceAdapters.deployAll(block.chainid);
  }
}
