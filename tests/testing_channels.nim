import std/[random, options]

import bb84pkg/core/[datatypes, errors]


type
  TestingQuantumChannel* = ref object of RootObj
    msgLength*: int


proc getRandomBit*(): Bit =
  rand(0..1) == 1


proc sendQubit*(self: TestingQuantumChannel, q: Qubit): void =
  echo $"[TESTING QUANTUM CHANNEL] Qubit sent: ({q.basis}, {q.value})"

proc receiveQubit*(self: TestingQuantumChannel): Qubit =
  echo "[TESTING QUANTUM CHANNEL] Qubit received"
  Qubit(basis: getRandomBasis(), value: getRandomBit())

proc sendQubitStream*(self: TestingQuantumChannel, qs: seq[Qubit]): void =
  echo "[TESTING QUANTUM CHANNEL] Qubit stream sent:"
  for q in qs:
    echo $"({q.basis}, {q.value})"

proc receiveQubitStream*(self: TestingQuantumChannel): seq[Qubit] =
  result = @[]
  for _ in 0..<self.msgLength:
    echo "[TESTING QUANTUM CHANNEL] Qubit stream received"
    result.add(Qubit(basis: getRandomBasis(), value: getRandomBit()))


type
  TestingClassicalChannel* = ref object of RootObj
    msgLength*: int


proc sendBasisStream*(self: TestingClassicalChannel, bs: seq[Basis]): void =
  echo "[TESTING CLASSICAL CHANNEL] Basis stream sent:"
  for b in bs:
    echo b

proc receiveBasisStream*(self: TestingClassicalChannel): seq[Basis] =
  result = @[]
  for _ in 0..<self.msgLength:
    echo "[TESTING CLASSICAL CHANNEL] Basis stream received"
    result.add(getRandomBasis())

proc sendBitStream*(self: TestingClassicalChannel, bs: seq[Option[Bit]]): void =
  echo "[TESTING CLASSICAL CHANNEL] Bit stream sent:"
  for b in bs:
    echo b

proc receiveBitStream*(self: TestingClassicalChannel): seq[Option[Bit]] =
  result = @[]
  for _ in 0..<self.msgLength:
    echo "[TESTING CLASSICAL CHANNEL] Bit stream received"
    result.add(some(getRandomBit()))


proc sendBoolStream*(self: TestingClassicalChannel, bs: seq[bool]): void =
  echo "[TESTING CLASSICAL CHANNEL] Bool stream sent:"
  for b in bs:
    echo b

proc receiveBoolStream*(self: TestingClassicalChannel): seq[bool] =
  result = @[]
  for _ in 0..<self.msgLength:
    echo "[TESTING CLASSICAL CHANNEL] Bool stream received"
    result.add(getRandomBit())
