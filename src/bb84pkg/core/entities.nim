import std/[options]

import ./datatypes


type
  Actor* = enum
    Sender,
    Receiver,
  Message* = ref object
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
