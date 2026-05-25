type
  BB84NiVisaError* = object of CatchableError
  BB84_NiVisa_FailedToOpenDefaultRMError * = object of BB84NiVisaError
  BB84_NiVisa_FailedToOpenInstrumentSessionError * = object of BB84NiVisaError
