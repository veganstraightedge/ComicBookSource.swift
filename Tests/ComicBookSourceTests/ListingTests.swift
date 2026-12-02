import Foundation
import Testing

@testable import ComicBookSource

@Suite struct ListingTests {
  @Test func holdsGroupsItemsAndWhereTheNextPageStarts() {
    let group = ComicBookSource.Group(id: "Image/Saga", title: "Saga")
    let item = ComicBookSource.Item(id: "Loose Comic.cbz", title: "Loose Comic")
    let listing = ComicBookSource.Listing(groups: [group], items: [item], nextCursor: "2")

    #expect(listing.groups == [group])
    #expect(listing.items == [item])
    #expect(listing.nextCursor == "2")
  }

  @Test func isEmptyAndLastByDefault() {
    let listing = ComicBookSource.Listing()

    #expect(listing.groups.isEmpty)
    #expect(listing.items.isEmpty)
    #expect(listing.nextCursor == nil)
  }

  @Test func aGroupHasAnIDAndATitle() {
    let group = ComicBookSource.Group(id: "Image/Saga", title: "Saga")

    #expect(group.id == "Image/Saga")
    #expect(group.title == "Saga")
  }
}
