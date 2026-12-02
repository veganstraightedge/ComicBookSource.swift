//
// ComicBookSourceError.swift
// ComicBookSource
//

import Foundation

/// Why browsing, searching or downloading from a `ComicBookSource.Source` failed.
///
/// A source may throw its own errors too, such as for a network failure.
///
/// ## Usage
/// ```swift
/// do {
///   let file = try await source.download(item, to: inbox)
/// } catch ComicBookSourceError.destinationExists(let url) {
///   print("Already downloaded: \(url.path)")
/// } catch ComicBookSourceError.unauthorized(let reason) {
///   print("Check the source's settings: \(reason)")
/// }
/// ```
public enum ComicBookSourceError: Error, Equatable, Sendable {
  /// No group in the source has this ID.
  case groupNotFound(id: String)

  /// No item in the source has this ID.
  case itemNotFound(id: String)

  /// The cursor isn't one the source gave out in a `Listing`.
  case invalidCursor(String)

  /// A download would replace the file already at this URL.
  case destinationExists(URL)

  /// The source refused the credentials it was given, for this reason, or needs some it wasn't.
  case unauthorized(String)
}

extension ComicBookSourceError: LocalizedError {
  /// What went wrong, in a sentence.
  public var errorDescription: String? {
    switch self {
    case .groupNotFound(let id):
      "There’s no group “\(id)” in this source."
    case .itemNotFound(let id):
      "There’s no item “\(id)” in this source."
    case .invalidCursor(let cursor):
      "“\(cursor)” isn’t a cursor this source gave out."
    case .destinationExists(let url):
      "There’s a file at \(url.path(percentEncoded: false)) already."
    case .unauthorized(let reason):
      "The source refused the credentials: \(reason)"
    }
  }
}
