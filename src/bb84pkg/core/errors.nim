type
  BB84Error* = object of CatchableError
  BB84_NoMessageError* = object of BB84Error
  BB84_InvalidBitValueError* = object of BB84Error
  BB84_ErrorThresholdExceededError* = object of BB84Error
