import
  std/[random, options, unittest, sugar]

import bb84pkg/core/[datatypes, entities, errors, hooks, bb84protocol]
import testing_channels


proc myCustomHook(qc: TestingQuantumChannel,
    cc: TestingClassicalChannel, msg: var Message): void =
  echo "hola"


test "Sender logic flow":
  let quantumChannel = TestingQuantumChannel(msgLength: 10)
  let classicalChannel = TestingClassicalChannel(msgLength: 10)
  var msg = some(Message(bits: @[false, false, true, true, false, false, false,
      true, true, false]))
  var protocol = BB84.newAsSender(quantumChannel = quantumChannel,
    classicalChannel = classicalChannel, msg = msg)
  protocol.sBasesConfirmed = myCustomHook
