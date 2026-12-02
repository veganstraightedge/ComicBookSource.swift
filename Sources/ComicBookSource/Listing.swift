//
// Listing.swift
// ComicBookSource
//

import Foundation

extension ComicBookSource {
  /// One page of what a `Source` lists when browsing or searching: groups to browse into, and items
  /// to download.
  ///
  /// When there's more, `nextCursor` is where the next page starts: hand it back to the same
  /// `browse(_:cursor:)` or `search(for:cursor:)`. It's `nil` on the last page.
  public struct Listing: Equatable, Hashable, Sendable {
    /// The groups on this page, to browse into.
    public let groups: [Group]
    /// The items on this page, to download.
    public let items: [Item]
    /// Where the next page starts, or `nil` on the last page.
    public let nextCursor: String?

    public init(groups: [Group] = [], items: [Item] = [], nextCursor: String? = nil) {
      self.groups = groups
      self.items = items
      self.nextCursor = nextCursor
    }
  }
}
