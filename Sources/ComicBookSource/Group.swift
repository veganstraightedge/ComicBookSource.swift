//
// Group.swift
// ComicBookSource
//

import Foundation

extension ComicBookSource {
  /// A place in a `Source` to browse into, such as a folder, a publisher, or a series.
  ///
  /// Hand it to `Source.browse(_:cursor:)` to list what's in it.
  public struct Group: Equatable, Hashable, Sendable, Identifiable {
    /// The source's ID for the group, which stays the same between visits, so it can be kept.
    public let id: String
    /// How the group is listed, such as "Saga".
    public let title: String

    public init(id: String, title: String) {
      self.id = id
      self.title = title
    }
  }
}
