import std/[random, sequtils, sugar, options]

type
  BB84* = object

type
  BB84Error* = object of CatchableError
  BB84_NoMessageError* = object of BB84Error
  BB84_InvalidBitValueError* = object of BB84Error
  BB84_ErrorThresholdExceededError* = object of BB84Error

type
  Bit* = bool
  Basis* = enum
    Plus, Minus, Zero, One
  Qubit* = ref object
    basis*: Basis
    value*: Bit

type
  Actor* = enum
    Sender,
    Receiver,
  Message* = object of RootObj
    bits*: seq[Bit]
    bases*: Option[seq[Basis]]
    siftedBits*: Option[seq[Bit]]
    finalKey*: Option[seq[Bit]]
  QuantumChannel* = concept c
    c.sendQubit(Qubit)
    c.receiveQubit() is Qubit
    c.sendQubitStream(seq[Qubit])
    c.receiveQubitStream() is seq[Qubit]
  ClassicalChannel* = concept c
    c.receiveBitStream() is seq[Option[Bit]]
    c.sendBitStream(seq[Option[Bit]])
    c.receiveBasisStream() is seq[Basis]
    c.sendBasisStream(seq[Basis])
    c.receiveBoolStream() is seq[bool]
    c.sendBoolStream(seq[bool])


converter intToBit*(x: int): Bit =
  if not (x in {0, 1}):
    raise newException(BB84_InvalidBitValueError, "Value must be 0 or 1")
  x == 1


const basisOptions = [Basis.Plus, Basis.Minus, Basis.Zero, Basis.One]
proc getRandomBasis*(): Basis =
  basisOptions[rand(0..3)]


proc senderStart*(_: typedesc[BB84]; quantumChannel: QuantumChannel;
    classicalChannel: ClassicalChannel; msg: var Message) =
  let quantumData = msg.bits.map(b => Qubit(basis: getRandomBasis(), value: b))
  msg.bases = some(quantumData.map(q => q.basis))

  quantumChannel.sendQubitStream(quantumData)
  let receiverBasis = classicalChannel.receiveBasisStream()

  let sharedBasisByIndex = collect:
    for index, basis in receiverBasis:
      msg.bases.get()[index] == basis

  classicalChannel.sendBoolStream(sharedBasisByIndex)

  let siftedBits = collect:
    for index, basisMatches in sharedBasisByIndex:
      if basisMatches:
        msg.bits[index]

  msg.siftedBits = some(siftedBits)


  let receiverSampleBits = classicalChannel.receiveBitStream()

  var sampleIndexes: seq[int] = @[]
  let errorBits = collect:
    for index, sampleBit in receiverSampleBits:
      if sampleBit.isSome():
        sampleIndexes.add(index)
        some(sampleBit.get() == msg.siftedBits.get()[index])
      else:
        none(bool)

  let errorRate = errorBits.countIt(it == some(false)) /
          sampleIndexes.len

  if (errorRate >= 0.11):
    raise newException(BB84_ErrorThresholdExceededError, "Error rate is too high")

  msg.finalKey = some(newSeq[Bit]())
  for index, bit in msg.siftedBits.get():
    if not (index in sampleIndexes):
      msg.finalKey.get().add(bit)


proc start*(_: typedesc[BB84]; actor: Actor; quantumChannel: QuantumChannel;
    classicalChannel: ClassicalChannel; msg: var Option[Message]) =
  case actor:
    of Actor.Sender:
      if msg.isNone:
        raise newException(BB84_NoMessageError, "No message provided for sender")
      BB84.senderStart(quantumChannel, classicalChannel, msg.get())
    of Actor.Receiver:
      discard



