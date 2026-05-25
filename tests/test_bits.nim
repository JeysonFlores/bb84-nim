
import std/unittest

import bb84pkg/core

test "Bit conversion from int":
  check intToBit(0) == false
  check intToBit(1) == true
