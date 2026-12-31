// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.0;

import '../BaseStableTest.sol';
import {CapAdaptersCodePlasma} from '../../scripts/DeployPlasma.s.sol';

contract USDCPlasmaTest is BaseStableTest {
  constructor()
    BaseStableTest(
      CapAdaptersCodePlasma.USDCAdapterCode(),
      14,
      ForkParams({network: 'plasma', blockNumber: 38590000})
    )
  {}
}
