import std/[random]

import ./errors


type
  Bit* = bool
  Basis* = enum
    Plus, Minus, Zero, One
  Qubit* = ref object
    basis*: Basis
    value*: Bit

converter intToBit*(x: int): Bit =
  if not (x in {0, 1}):
    raise newException(BB84_InvalidBitValueError, "Value must be 0 or 1")
  x == 1


const basesOptions = [Basis.Plus, Basis.Minus, Basis.Zero, Basis.One]
proc getRandomBasis*(): Basis =
  basesOptions[rand(0..3)]
