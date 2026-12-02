import Foundation
import Synchronization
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

  @Test func listsAPageAtATime() async throws {
    let source = ComicBookSource.FolderSource(root: library, pageSize: 3)

    let first = try await source.browse(nil, cursor: nil)
    let second = try await source.browse(nil, cursor: first.nextCursor)

    #expect(first.groups.map(\.id) == ["Dark Horse", "Image"])
    #expect(first.items.map(\.id) == ["Loose Comic.cbt"])
    #expect(first.nextCursor == "3")
    #expect(second.groups.isEmpty)
    #expect(second.items.map(\.id) == ["Pokémon Adventures 1.cbz"])
    #expect(second.nextCursor == nil)
  }

  @Test func aPageCanStartAmongTheGroups() async throws {
    let source = ComicBookSource.FolderSource(root: library, pageSize: 2)

    let listing = try await source.browse(nil, cursor: "1")

    #expect(listing.groups.map(\.id) == ["Image"])
    #expect(listing.items.map(\.id) == ["Loose Comic.cbt"])
    #expect(listing.nextCursor == "3")
  }

  @Test func aCursorPastTheEndIsAnEmptyLastPage() async throws {
    let source = ComicBookSource.FolderSource(root: library)

    let listing = try await source.browse(nil, cursor: "40")

    #expect(listing == ComicBookSource.Listing())
  }

  @Test(arguments: ["later", "-1", "1.5", "01", ""])
  func throwsForACursorItDidNotGiveOut(cursor: String) async throws {
    let source = ComicBookSource.FolderSource(root: library)

    await #expect(throws: ComicBookSourceError.invalidCursor(cursor)) {
      try await source.browse(nil, cursor: cursor)
    }
  }

  @Test func searchesTheNamesOfEverythingInItForEveryWord() async throws {
    let source = ComicBookSource.FolderSource(root: library)

    let listing = try await source.search(for: "SAGA 1", cursor: nil)

    #expect(listing.groups.isEmpty)
    #expect(listing.items.map(\.id) == ["Image/Saga/Saga 1.cbz", "Image/Saga/Saga 10.cbz"])
    #expect(listing.nextCursor == nil)
  }

  @Test func findsSubfoldersTooFirst() async throws {
    let source = ComicBookSource.FolderSource(root: library)

    let listing = try await source.search(for: "saga", cursor: nil)

    #expect(listing.groups == [ComicBookSource.Group(id: "Image/Saga", title: "Saga")])
    #expect(listing.items.map(\.id) == ["Image/Saga/Saga 1.cbz", "Image/Saga/Saga 2.cbz", "Image/Saga/Saga 10.cbz"])
  }

  @Test func ignoresAccents() async throws {
    let source = ComicBookSource.FolderSource(root: library)

    let listing = try await source.search(for: "pokemon", cursor: nil)

    #expect(listing.items.map(\.id) == ["Pokémon Adventures 1.cbz"])
  }

  @Test func searchesTitlesNotFormats() async throws {
    let source = ComicBookSource.FolderSource(root: library)

    let listing = try await source.search(for: "cbz", cursor: nil)

    #expect(listing == ComicBookSource.Listing())
  }

  @Test func findsNothingForABlankQuery() async throws {
    let source = ComicBookSource.FolderSource(root: library)

    let listing = try await source.search(for: "  ", cursor: nil)

    #expect(listing == ComicBookSource.Listing())
  }

  @Test func searchesAPageAtATime() async throws {
    let source = ComicBookSource.FolderSource(root: library, pageSize: 2)

    let first = try await source.search(for: "saga", cursor: nil)
    let second = try await source.search(for: "saga", cursor: first.nextCursor)

    #expect(first.groups.map(\.id) == ["Image/Saga"])
    #expect(first.items.map(\.id) == ["Image/Saga/Saga 1.cbz"])
    #expect(second.items.map(\.id) == ["Image/Saga/Saga 2.cbz", "Image/Saga/Saga 10.cbz"])
    #expect(second.nextCursor == nil)
  }

  @Test func downloadsByCopyingTheFileIntoAFolder() async throws {
    let source = ComicBookSource.FolderSource(root: library)
    let inbox = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: inbox) }
    let item = ComicBookSource.Item(id: "Image/Saga/Saga 1.cbz", title: "Saga 1")

    let file = try await source.download(item, to: inbox) { _ in }

    #expect(file == inbox.appending(component: "Saga 1.cbz"))
    #expect(try Data(contentsOf: file) == Data(contentsOf: library.appending(path: "Image/Saga/Saga 1.cbz")))
  }

  @Test func makesTheFolderWhenItIsNotThere() async throws {
    let source = ComicBookSource.FolderSource(root: library)
    let inbox = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: inbox) }
    let item = ComicBookSource.Item(id: "Loose Comic.cbt", title: "Loose Comic")

    let file = try await source.download(item, to: inbox.appending(path: "New/Inbox")) { _ in }

    #expect(file == inbox.appending(path: "New/Inbox/Loose Comic.cbt"))
    #expect(FileManager.default.fileExists(atPath: file.path(percentEncoded: false)))
  }

  @Test func reportsProgressAsEachChunkIsWritten() async throws {
    let source = ComicBookSource.FolderSource(root: library, chunkSize: 64)
    let inbox = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: inbox) }
    let item = ComicBookSource.Item(id: "Image/Saga/Saga 1.cbz", title: "Saga 1")
    let reports = Mutex<[ComicBookSource.DownloadProgress]>([])

    _ = try await source.download(item, to: inbox) { progress in
      reports.withLock { $0.append(progress) }
    }

    #expect(
      reports.withLock(\.self) == [
        ComicBookSource.DownloadProgress(bytesWritten: 0, totalBytes: 175),
        ComicBookSource.DownloadProgress(bytesWritten: 64, totalBytes: 175),
        ComicBookSource.DownloadProgress(bytesWritten: 128, totalBytes: 175),
        ComicBookSource.DownloadProgress(bytesWritten: 175, totalBytes: 175),
      ]
    )
  }

  @Test func doesNotReplaceAFileAlreadyThere() async throws {
    let source = ComicBookSource.FolderSource(root: library)
    let inbox = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: inbox) }
    let item = ComicBookSource.Item(id: "Image/Saga/Saga 1.cbz", title: "Saga 1")
    let existing = inbox.appending(component: "Saga 1.cbz")
    try FileManager.default.createDirectory(at: inbox, withIntermediateDirectories: true)
    try Data("mine".utf8).write(to: existing)

    await #expect(throws: ComicBookSourceError.destinationExists(existing)) {
      try await source.download(item, to: inbox) { _ in }
    }
    #expect(try Data(contentsOf: existing) == Data("mine".utf8))
  }

  @Test func stopsAndRemovesThePartialFileWhenCancelled() async throws {
    let source = ComicBookSource.FolderSource(root: library, chunkSize: 64)
    let inbox = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: inbox) }
    let item = ComicBookSource.Item(id: "Image/Saga/Saga 1.cbz", title: "Saga 1")

    let download = Task {
      withUnsafeCurrentTask { $0?.cancel() }
      return try await source.download(item, to: inbox) { _ in }
    }

    await #expect(throws: CancellationError.self) { try await download.value }
    #expect(!FileManager.default.fileExists(atPath: inbox.appending(component: "Saga 1.cbz").path(percentEncoded: false)))
  }

  @Test(arguments: [
    "Image/Saga/Saga 99.cbz", "Image/Saga/notes.txt", "Image/Saga/.Saga 3.cbz", "Image/Saga", "../Library/Loose Comic.cbt",
  ])
  func throwsForAnItemItDoesNotHave(id: String) async throws {
    let source = ComicBookSource.FolderSource(root: library)
    let inbox = temporaryFolder()
    defer { try? FileManager.default.removeItem(at: inbox) }
    let item = ComicBookSource.Item(id: id, title: "Elsewhere")

    await #expect(throws: ComicBookSourceError.itemNotFound(id: id)) {
      try await source.download(item, to: inbox) { _ in }
    }
  }

  @Test(arguments: ["Marvel", "Image/Saga/Saga 1.cbz", "../Library", "Image/../Image", "/Image", ""])
  func throwsForAGroupItDoesNotHave(id: String) async throws {
    let source = ComicBookSource.FolderSource(root: library)
    let group = ComicBookSource.Group(id: id, title: "Elsewhere")

    await #expect(throws: ComicBookSourceError.groupNotFound(id: id)) {
      try await source.browse(group, cursor: nil)
    }
  }

  /// A folder in the temporary directory that isn't there yet.
  private func temporaryFolder() -> URL {
    FileManager.default.temporaryDirectory.appending(component: "ComicBookSourceTests-\(UUID().uuidString)")
  }
}
