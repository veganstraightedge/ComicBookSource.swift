//
// Source.swift
// ComicBookSource
//

import Foundation

extension ComicBookSource {
  /// A place comic book files can be browsed, searched and downloaded from, such as a website, a
  /// server, or a folder.
  ///
  /// Each place has its own package, built on this one, and `FolderSource` is built in. They all
  /// work the same way:
  ///
  /// ```swift
  /// let top = try await source.browse(nil, cursor: nil)          // the source's top level
  /// let saga = try await source.browse(top.groups[0], cursor: nil)
  /// let found = try await source.search(for: "saga", cursor: nil)
  /// let file = try await source.download(found.items[0], to: inbox) { progress in
  ///   print(progress.fractionCompleted ?? 0)
  /// }
  /// ```
  ///
  /// A listing comes a page at a time: while its `nextCursor` isn't `nil`, hand it back to the same
  /// call for the next page.
  ///
  /// Show `name`, linked to `homeURL`, wherever what a source lists appears.
  public protocol Source: Sendable {
    /// The source's name, such as "Comic Book Plus".
    var name: String { get }

    /// The source's home page, to link to when showing what it lists.
    var homeURL: URL { get }

    /// What a person needs to type in before the source can be used, to draw its settings form
    /// from. What's typed in is handed to the source's own initializer.
    var credentials: Credentials { get }

    /// One page of what's in `group`, or in the source's top level when `group` is `nil`, starting
    /// at `cursor`, or at the first page when `cursor` is `nil`.
    ///
    /// Throws `ComicBookSourceError.groupNotFound` for a group the source doesn't have, and
    /// `ComicBookSourceError.invalidCursor` for a cursor it didn't give out.
    func browse(_ group: Group?, cursor: String?) async throws -> Listing

    /// One page of what the source finds for `query`, starting at `cursor`, or at the first page
    /// when `cursor` is `nil`.
    ///
    /// Throws `ComicBookSourceError.invalidCursor` for a cursor the source didn't give out.
    func search(for query: String, cursor: String?) async throws -> Listing

    /// Downloads `item` into `folder`, making the folder when it isn't there, and returns the
    /// downloaded file's URL.
    ///
    /// `progress` is called as the file is written, and at least once when it's done. Throws
    /// `ComicBookSourceError.itemNotFound` for an item the source doesn't have, and
    /// `ComicBookSourceError.destinationExists` rather than replace a file.
    func download(
      _ item: Item,
      to folder: URL,
      progress: @escaping @Sendable (DownloadProgress) -> Void
    ) async throws -> URL
  }
}

extension ComicBookSource.Source {
  /// The first page of what's in `group`, or in the source's top level when `group` is `nil`.
  public func browse(_ group: ComicBookSource.Group? = nil) async throws -> ComicBookSource.Listing {
    try await browse(group, cursor: nil)
  }

  /// The first page of what the source finds for `query`.
  public func search(for query: String) async throws -> ComicBookSource.Listing {
    try await search(for: query, cursor: nil)
  }

  /// Downloads `item` into `folder`, as `download(_:to:progress:)` does, without reporting
  /// progress.
  public func download(_ item: ComicBookSource.Item, to folder: URL) async throws -> URL {
    try await download(item, to: folder) { _ in }
  }
}
