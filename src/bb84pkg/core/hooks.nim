import ./entities


type Hook*[QC: QuantumChannel, CC: ClassicalChannel] = proc(qc: QC, cc: CC,
    msg: var Message): void


proc defaultHook*[QC: QuantumChannel, CC: ClassicalChannel](
  _: QC, _: CC, _: var Message
): void =
  discard
