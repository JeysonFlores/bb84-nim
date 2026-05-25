import
  std/[random, options, unittest]

import bb84pkg/core
import testing_channels


test "Sender logic flow":
  let quantumChannel = TestingQuantumChannel(msgLength: 10)
  let classicalChannel = TestingClassicalChannel(msgLength: 10)
  var msg = some(Message(bits: @[false, false, true, true, false, false, false,
      true, true, false]))
  BB84.start(actor = Actor.Sender, quantumChannel = quantumChannel,
    classicalChannel = classicalChannel, msg = msg)
