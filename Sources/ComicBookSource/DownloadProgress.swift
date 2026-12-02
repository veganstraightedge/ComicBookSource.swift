//
// DownloadProgress.swift
// ComicBookSource
//

import Foundation

extension ComicBookSource {
  /// How far along a download is, handed to the `progress` closure of
  /// `Source.download(_:to:progress:)` as the file is written.
  public struct DownloadProgress: Equatable, Hashable, Sendable {
    /// How many bytes are written so far.
    public let bytesWritten: Int64
    /// How many bytes the whole file is, or `nil` when the source doesn't know.
    public let totalBytes: Int64?

    public init(bytesWritten: Int64, totalBytes: Int64?) {
      self.bytesWritten = bytesWritten
      self.totalBytes = totalBytes
    }

    /// The share of the file written so far, from 0 to 1, or `nil` when the total isn't known.
    public var fractionCompleted: Double? {
      guard let totalBytes else { return nil }
      guard totalBytes > 0 else { return 1 }

      return Double(bytesWritten) / Double(totalBytes)
    }
  }
}
