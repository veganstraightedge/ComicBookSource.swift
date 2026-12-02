import Foundation
import Testing

@testable import ComicBookSource

@Suite struct SourceTests {
  let source: any ComicBookSource.Source = ComicBookSource.FolderSource(
    root: Bundle.module.url(forResource: "Fixtures/Library", withExtension: nil)!
  )

  @Test func browsesTheTopLevelsFirstPage() async throws {
    let listing = try await source.browse()

    #expect(listing == (try await source.browse(nil, cursor: nil)))
  }

  @Test func browsesAGroupsFirstPage() async throws {
    let saga = ComicBookSource.Group(id: "Image/Saga", title: "Saga")

    let listing = try await source.browse(saga)

    #expect(listing == (try await source.browse(saga, cursor: nil)))
  }

  @Test func searchesForTheFirstPage() async throws {
    let listing = try await source.search(for: "saga")

    #expect(listing == (try await source.search(for: "saga", cursor: nil)))
  }

  @Test func downloadsWithoutReportingProgress() async throws {
    let inbox = FileManager.default.temporaryDirectory.appending(component: "SourceTests-\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: inbox) }
    let item = ComicBookSource.Item(id: "Loose Comic.cbt", title: "Loose Comic")

    let file = try await source.download(item, to: inbox)

    #expect(file == inbox.appending(component: "Loose Comic.cbt"))
  }
}
