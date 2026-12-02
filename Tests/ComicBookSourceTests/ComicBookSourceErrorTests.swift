import Foundation
import Testing

@testable import ComicBookSource

@Suite struct ComicBookSourceErrorTests {
  @Test func describesAGroupThatIsNotThere() {
    let error = ComicBookSourceError.groupNotFound(id: "Marvel")

    #expect(error.localizedDescription == "There’s no group “Marvel” in this source.")
  }

  @Test func describesAnItemThatIsNotThere() {
    let error = ComicBookSourceError.itemNotFound(id: "Saga 99.cbz")

    #expect(error.localizedDescription == "There’s no item “Saga 99.cbz” in this source.")
  }

  @Test func describesACursorFromSomewhereElse() {
    let error = ComicBookSourceError.invalidCursor("later")

    #expect(error.localizedDescription == "“later” isn’t a cursor this source gave out.")
  }

  @Test func describesAFileInTheWay() {
    let error = ComicBookSourceError.destinationExists(URL(filePath: "/tmp/Saga 1.cbz"))

    #expect(error.localizedDescription == "There’s a file at /tmp/Saga 1.cbz already.")
  }

  @Test func describesCredentialsTheSourceRefused() {
    let error = ComicBookSourceError.unauthorized("The token has expired.")

    #expect(error.localizedDescription == "The source refused the credentials: The token has expired.")
  }
}
