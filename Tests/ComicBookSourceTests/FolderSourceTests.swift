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
}
