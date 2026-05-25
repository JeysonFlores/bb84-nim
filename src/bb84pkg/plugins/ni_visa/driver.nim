type
  ViSession* {.importc: "ViSession", header: "visa.h".} = object
  ViRsrc* {.importc: "ViRsrc", header: "visa.h".} = cstring
  ViAccessMode* {.importc: "ViAccessMode", header: "visa.h".} = culong
  ViUInt32* {.importc: "ViUInt32", header: "visa.h".} = cuint
  ViStatus* {.importc: "ViStatus", header: "visa.h".} = cint


proc openDefaultRM*(session: ptr ViSession): ViStatus {.importc: "viOpenDefaultRM",
    header: "visa.h".}

proc open*(session: ViSession, expr: ViRsrc, mode: ViAccessMode,
    timeout: ViUInt32, vi: ptr ViSession): ViStatus {.importc: "viOpen",
    header: "visa.h".}

proc close*(vi: ViSession): ViStatus {.importc: "viClose", header: "visa.h".}
