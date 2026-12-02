import Foundation
import Testing

@testable import ComicBookSource

@Suite struct ItemTests {
  @Test func holdsWhatASourceKnowsAboutAFile() {
    let item = ComicBookSource.Item(
      id: "Image/Saga/Saga 1.cbz",
      title: "Saga 1",
      series: "Saga",
      number: "1",
      year: 2012,
      publisher: "Image",
      coverURL: URL(string: "https://example.com/saga-1.jpg"),
      fileSize: 1_234,
      format: "cbz"
    )

    #expect(item.id == "Image/Saga/Saga 1.cbz")
    #expect(item.title == "Saga 1")
    #expect(item.series == "Saga")
    #expect(item.number == "1")
    #expect(item.year == 2012)
    #expect(item.publisher == "Image")
    #expect(item.coverURL == URL(string: "https://example.com/saga-1.jpg"))
    #expect(item.fileSize == 1_234)
    #expect(item.format == "cbz")
  }

  @Test func needsOnlyAnIDAndATitle() {
    let item = ComicBookSource.Item(id: "42", title: "Saga 1")

    #expect(item.series == nil)
    #expect(item.number == nil)
    #expect(item.year == nil)
    #expect(item.publisher == nil)
    #expect(item.coverURL == nil)
    #expect(item.fileSize == nil)
    #expect(item.format == nil)
  }
}
