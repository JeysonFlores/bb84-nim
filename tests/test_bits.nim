
import std/[random, unittest]

import bb84pkg/core/[datatypes, errors]

test "Bit conversion from int":
  check intToBit(0) == false
  check intToBit(1) == true

  expect BB84_InvalidBitValueError:
    discard intToBit(rand(2..100))

  expect BB84_InvalidBitValueError:
    discard intToBit(rand(-100..(-1)))

