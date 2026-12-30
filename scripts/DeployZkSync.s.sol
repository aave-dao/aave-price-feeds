// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import {ZkSyncScript} from 'solidity-utils/contracts/utils/ScriptUtils.sol';
import {WindDownFixedPriceAdapters} from './WindDownFixedPriceAdapters.sol';

contract DeployWindDownAdaptersZkSync is ZkSyncScript {
  function run() external broadcast {
    WindDownFixedPriceAdapters.deployAll(block.chainid);
  }
}
