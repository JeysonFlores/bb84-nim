import std/[random, sequtils, sugar, options]


type
  BB84Error* = object of CatchableError
  BB84_InvalidBitValueError* = object of BB84Error
  BB84_ErrorThresholdExceededError* = object of BB84Error

type
  Bit* = bool
  Basis* = enum
    Plus = "+"
    Minus = "-"
    Zero = "0"
    One = "1"
  Qubit* = ref object
    basis: Basis
    value: Bit

type
  Sender* = object of RootObj
    stored_bits: seq[Bit]
    stored_bases: seq[Basis]
    sifted_bits: seq[Bit]
    final_key: seq[Bit]
  Receiver* = object of RootObj
    received_bases: seq[Basis]
    received_qubits: seq[Qubit]

type
  PhysicalChannel* = concept e
    e.sendQubit(q: Qubit): void
    e.receiveQubit(): Qubit
    e.sendQubitStream(qs: seq[Qubit]): void
    e.receiveQubitStream(): seq[Qubit]

    e.receiveBitStream(): seq[Option[Bit]]
    e.sendBitStream(data: seq[Option[Bit]]): void

    e.receiveBasisStream(): seq[Basis]
    e.sendBasisStream(bs: seq[Basis]): void

    e.receiveBoolStream(): seq[bool]
    e.sendBoolStream(bs: seq[bool]): void


converter intToBit*(x: int): Bit =
  if not (x in {0, 1}):
    raise newException(BB84_InvalidBitValueError, "Value must be 0 or 1")
  x == 1

const basisOptions* = [Basis.Plus, Basis.Zero, Basis.Minus, Basis.One]
proc getRandomBasis*(): Basis =
  basisOptions[rand(0..3)]

proc senderStart*(sender: Sender, channel: PhysicalChannel, data: seq[Bit]) =
  let quantumData = data.map(b => Qubit(basis: getRandomBasis(), value: b))
  sender.stored_bases = quantumData.map(q => q.basis)
  sender.stored_bits = data

  channel.sendQubitStream(quantumData)
  let receiverBasis = channel.receiveBasisStream()

  let sharedBasisByIndex = collect:
    for index, basis in receiverBasis:
      sender.stored_bases[index] == basis

  channel.sendBoolStream(sharedBasisByIndex)

  sender.sifted_bits = collect:
    for index, basisMatches in sharedBasisByIndex:
      if basisMatches:
        sender.stored_bits[index]

  let receiverSampleBits = channel.receiveBitStream()

  var sampleIndexes = @[]
  let errorBits = collect:
    for index, sampleBit in receiverSampleBits:
      case sampleBit:
        of Some(bit):
          sampleIndexes.add(index)
          some(bit == sender.sifted_bits[index])
        of None():
          none()

  let errorRate = errorBits.count(bit => bit == some(false)) /
          sampleIndexes.len

  if (errorRate >= 0.11):
    raise newException(BB84_ErrorThresholdExceededError, "Error rate is too high")

  for index, bit in sender.sifted_bits:
    if not (index in sampleIndexes):
      sender.final_key.add(bit)











