import ./[driver, errors]


type
  NiVisaQuantumChannel* = ref object of RootObj
    resourceManager*: ViSession
    instrumentSession*: ViSession
    resource*: string
    bufferSize*: int


proc new*(_: typedesc[NiVisaQuantumChannel], resource: string,
    bufferSize: int): NiVisaQuantumChannel =
  NiVisaQuantumChannel(
    resourceManager: ViSession(),
    instrumentSession: ViSession(),
    resource: resource,
    bufferSize: bufferSize
  )

proc `=destroy`(qc: NiVisaQuantumChannel): void =
  discard qc.resourceManager.close()
  discard qc.instrumentSession.close()

proc sendQubitStream(qc: NiVisaQuantumChannel, stream: seq[Qubit]): void =
  if qc.resourceManager.openDefaultRM() != 0:
    raise newException(BB84_NiVisa_FailedToOpenDefaultRMError, "Failed to open default RM")

  if qc.resourceManager.open(qc.resource, 0, 0, addr qc.instrumentSession) != 0:
    raise newException(BB84_NiVisa_FailedToOpenInstrumentSessionError, "Failed to open instrument session")
