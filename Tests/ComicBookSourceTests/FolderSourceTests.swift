import Foundation
import Testing

@testable import ComicBookSource

@Suite struct FolderSourceTests {
  let library = Bundle.module.url(forResource: "Fixtures/Library", withExtension: nil)!

  @Test func isNamedForItsFolder() {
    let source = ComicBookSource.FolderSource(root: library)

    #expect(source.name == "Library")
  }

  @Test func canBeNamed() {
    let source = ComicBookSource.FolderSource(root: library, name: "Shop Scans")

    #expect(source.name == "Shop Scans")
  }

  @Test func homeIsItsFolder() {
    let source = ComicBookSource.FolderSource(root: library)

    #expect(source.homeURL == library)
  }

  @Test func needsNoCredentials() {
    let source = ComicBookSource.FolderSource(root: library)

    #expect(source.credentials == .notRequired)
  }

  @Test func browsesItsTopLevelSubfoldersFirst() async throws {
    let source = ComicBookSource.FolderSource(root: library)

    let listing = try await source.browse(nil, cursor: nil)

    #expect(
      listing.groups == [
        ComicBookSource.Group(id: "Dark Horse", title: "Dark Horse"),
        ComicBookSource.Group(id: "Image", title: "Image"),
      ]
    )
    #expect(listing.items.map(\.id) == ["Loose Comic.cbt", "Pokémon Adventures 1.cbz"])
    #expect(listing.nextCursor == nil)
  }

  @Test func listsAComicBookFileAsAnItem() async throws {
    let source = ComicBookSource.FolderSource(root: library)

    let listing = try await source.browse(nil, cursor: nil)

    #expect(
      listing.items.first
        == ComicBookSource.Item(id: "Loose Comic.cbt", title: "Loose Comic", fileSize: 2_048, format: "cbt")
    )
  }

  @Test func browsesIntoASubfolderInNumberOrder() async throws {
    let source = ComicBookSource.FolderSource(root: library)
    let saga = ComicBookSource.Group(id: "Image/Saga", title: "Saga")

    let listing = try await source.browse(saga, cursor: nil)

    #expect(listing.groups.isEmpty)
    #expect(listing.items.map(\.id) == ["Image/Saga/Saga 1.cbz", "Image/Saga/Saga 2.cbz", "Image/Saga/Saga 10.cbz"])
  }

  @Test func leavesOutHiddenFilesAndFilesThatAreNotComicBooks() async throws {
    let source = ComicBookSource.FolderSource(root: library)
    let saga = ComicBookSource.Group(id: "Image/Saga", title: "Saga")

    let listing = try await source.browse(saga, cursor: nil)

    #expect(!listing.items.map(\.title).contains("notes"))
    #expect(!listing.items.map(\.title).contains(".Saga 3"))
  }

  @Test(arguments: ["Marvel", "Image/Saga/Saga 1.cbz", "../Library", "Image/../Image", "/Image", ""])
  func throwsForAGroupItDoesNotHave(id: String) async throws {
    let source = ComicBookSource.FolderSource(root: library)
    let group = ComicBookSource.Group(id: id, title: "Elsewhere")

    await #expect(throws: ComicBookSourceError.groupNotFound(id: id)) {
      try await source.browse(group, cursor: nil)
    }
  }
}
