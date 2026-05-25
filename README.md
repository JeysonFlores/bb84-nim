# Nim BB84 Protocol

A bare-metal friendly implementation of the BB84 Quantum Key Distribution (QKD) Protocol, written in [Nim](https://nim-lang.org/).

## Overview

This project is intended as a library to reduce the boilerplate code needed for physical, bare-metal implementations of the BB84 protocol. 

While the protocol can be run through cloud-based quantum services like Amazon Braket, those solutions abstract away the physical layer and tie you to the cloud. I built this library specifically to target hardware integrations.

## Why Nim?

In hardware and embedded systems, low-level languages like C are the standard. 

I chose Nim because it provides a modern syntax but compiles directly to C. This allows the resulting binaries to be lightweight enough to run on microcontrollers, embedded systems, or resource-limited devices that handle the physical implementation of the protocol.

## Generic Hardware Interface

The library uses a generic interface based on Nim concepts (`QuantumChannel` and `ClassicalChannel`). This allows you to implement your own custom hardware logic and connect it to the protocol logic.

You can interface with drivers and controllers for:
* Lasers (for photon emission)
* Single-photon avalanche diodes (SPADs) (for photon detection)
* FPGAs (for signal processing and synchronization)

By wrapping the hardware logic in types that satisfy the `QuantumChannel` and `ClassicalChannel` definitions, the library handles the underlying protocol operations (basis selection, sifting, error estimation).

## Quick Start

### 1. Define custom channels
Implement the required procedures for the quantum and classical hardware layers:

```nim
import bb84pkg/core

type 
  MyHardwareQuantumChannel = object
    # Hardware state (e.g., GPIO pins, FPGA interface)

proc sendQubit(x: MyHardwareQuantumChannel, q: Qubit): void =
  # Trigger laser with the specific polarization
  discard

# Implement remaining Quantum/Classical Channel requirements
```

### 2. Run the protocol
Pass the hardware channels into the protocol engine:

```nim
import std/options
import bb84pkg/core

let quantumChannel = MyHardwareQuantumChannel()
let classicalChannel = MyHardwareClassicalChannel()

var msg = some(Message(bits: @[false, true, true, false]))

# Start the sender process
BB84.start(
  actor = Actor.Sender, 
  quantumChannel = quantumChannel,
  classicalChannel = classicalChannel, 
  msg = msg
)

# Access the final final key
echo "Final Key: ", msg.get().finalKey.get()
```

## License
MIT License. See `LICENSE` for details.
