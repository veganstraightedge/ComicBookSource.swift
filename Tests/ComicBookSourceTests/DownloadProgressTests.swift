import Foundation
import Testing

@testable import ComicBookSource

@Suite struct DownloadProgressTests {
  @Test func isTheShareOfBytesWrittenSoFar() {
    let progress = ComicBookSource.DownloadProgress(bytesWritten: 25, totalBytes: 100)

    #expect(progress.fractionCompleted == 0.25)
  }

  @Test func isUnknownWithoutATotal() {
    let progress = ComicBookSource.DownloadProgress(bytesWritten: 25, totalBytes: nil)

    #expect(progress.fractionCompleted == nil)
  }

  @Test func isCompleteForAnEmptyFile() {
    let progress = ComicBookSource.DownloadProgress(bytesWritten: 0, totalBytes: 0)

    #expect(progress.fractionCompleted == 1)
  }
}
