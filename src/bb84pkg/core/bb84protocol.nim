import std/[options, sequtils, sugar]

import ./[datatypes, entities, errors, hooks]


type BB84*[QC: QuantumChannel, CC: ClassicalChannel] = object
  case actorType*: Actor:
  of Actor.Sender:
    sProtocolStart*: Hook[QC, CC]
    sBasesDefined*: Hook[QC, CC]
    sQubitsSent*: Hook[QC, CC]
    sBasesShared*: Hook[QC, CC]
    sBasesConfirmed*: Hook[QC, CC]
    sSiftedKeyGenerated*: Hook[QC, CC]
    sSampleBitsReceived*: Hook[QC, CC]
    sErrorCheckFailed*: Hook[QC, CC]
    sErrorCheckSucceeded*: Hook[QC, CC]
    sProtocolFinished*: Hook[QC, CC]
  of Actor.Receiver:
    rProtocolStart*: Hook[QC, CC]
    rQubitsReceived*: Hook[QC, CC]
    rBasesDecided*: Hook[QC, CC]
    rBasesShared*: Hook[QC, CC]
    rBasesConfirmed*: Hook[QC, CC]
    rSiftedKeyGenerated*: Hook[QC, CC]
    rSampleBitsSent*: Hook[QC, CC]
    rErrorCheckFailed*: Hook[QC, CC]
    rErrorCheckSucceeded*: Hook[QC, CC]
    rProtocolFinished*: Hook[QC, CC]


proc newAsSender*[QC: QuantumChannel, CC: ClassicalChannel](
  _: typedesc[BB84],
  quantumChannel: QC,
  classicalChannel: CC,
  msg: var Option[Message],
  protocolStart: Hook[QC, CC] = defaultHook,
  basesDefined: Hook[QC, CC] = defaultHook,
  qubitsSent: Hook[QC, CC] = defaultHook,
  basesShared: Hook[QC, CC] = defaultHook,
  basesConfirmed: Hook[QC, CC] = defaultHook,
  siftedKeyGenerated: Hook[QC, CC] = defaultHook,
  sampleBitsReceived: Hook[QC, CC] = defaultHook,
  errorCheckFailed: Hook[QC, CC] = defaultHook,
  errorCheckSucceeded: Hook[QC, CC] = defaultHook,
  protocolFinished: Hook[QC, CC] = defaultHook
): BB84[QC, CC] =
  result = BB84[QC, CC](
    actorType: Actor.Sender,
    sProtocolStart: protocolStart,
    sBasesDefined: basesDefined,
    sQubitsSent: qubitsSent,
    sBasesShared: basesShared,
    sBasesConfirmed: basesConfirmed,
    sSiftedKeyGenerated: siftedKeyGenerated,
    sSampleBitsReceived: sampleBitsReceived,
    sErrorCheckFailed: errorCheckFailed,
    sErrorCheckSucceeded: errorCheckSucceeded,
    sProtocolFinished: protocolFinished
  )


proc runSender*[QC: QuantumChannel, CC: ClassicalChannel](
    protocol: BB84[QC, CC]; quantumChannel: QC; classicalChannel: CC;
    msg: var Option[Message]) =
  protocol.sProtocolStart(quantumChannel, classicalChannel, msg)

  let quantumData = msg.bits.map(b => Qubit(basis: getRandomBasis(), value: b))
  msg.bases = some(quantumData.map(q => q.basis))
  protocol.sBasesDefined(quantumChannel, classicalChannel, msg)

  quantumChannel.sendQubitStream(quantumData)
  protocol.sQubitsSent(quantumChannel, classicalChannel, msg)

  let receiverBasis = classicalChannel.receiveBasisStream()
  protocol.sBasesShared(quantumChannel, classicalChannel, msg)

  let sharedBasisByIndex = collect:
    for index, basis in receiverBasis:
      msg.bases.get()[index] == basis

  classicalChannel.sendBoolStream(sharedBasisByIndex)
  protocol.sBasesConfirmed(quantumChannel, classicalChannel, msg)

  let siftedBits = collect:
    for index, basisMatches in sharedBasisByIndex:
      if basisMatches:
        msg.bits[index]

  msg.siftedBits = some(siftedBits)
  protocol.sSiftedKeyGenerated(quantumChannel, classicalChannel, msg)

  let receiverSampleBits = classicalChannel.receiveBitStream()
  protocol.sSampleBitsReceived(quantumChannel, classicalChannel, msg)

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
    protocol.sErrorCheckFailed(quantumChannel, classicalChannel, msg)
    raise newException(BB84_ErrorThresholdExceededError, "Error rate is too high")

  protocol.sErrorCheckSucceeded(quantumChannel, classicalChannel, msg)

  msg.finalKey = some(newSeq[Bit]())
  for index, bit in msg.siftedBits.get():
    if not (index in sampleIndexes):
      msg.finalKey.get().add(bit)

  protocol.sProtocolFinished(quantumChannel, classicalChannel, msg)


proc start*[QC: QuantumChannel, CC: ClassicalChannel](
    protocol: BB84[QC, CC]; quantumChannel: QC; classicalChannel: CC;
    msg: var Option[Message]) =
  case protocol.actorType:
  of Actor.Sender:
    if msg.isNone:
      raise newException(BB84_NoMessageError, "No message provided for sender")
    runSender(protocol, quantumChannel, classicalChannel, msg)
  of Actor.Receiver:
    discard
