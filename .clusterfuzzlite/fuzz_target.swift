import Foundation

@_cdecl("LLVMFuzzerTestOneInput")
public func fuzzOneInput(_ data: UnsafePointer<UInt8>, _ size: Int) -> Int32 {
  let bytes = Array(UnsafeBufferPointer(start: data, count: size))
  guard bytes.count >= 4 else { return 0 }
  let raw = Int32(bytes[0])
    | (Int32(bytes[1]) << 8)
    | (Int32(bytes[2]) << 16)
    | (Int32(bytes[3]) << 24)
  let date = Date(timeIntervalSince1970: Double(raw))
  _ = QuoteRotation.dayNumber(for: date)
  return 0
}
