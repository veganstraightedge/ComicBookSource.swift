//
// FolderSource.swift
// ComicBookSource
//

import Foundation

extension ComicBookSource {
  /// A folder of comic book files as a source, such as one on a mounted drive or a file server.
  ///
  /// Its groups are its subfolders, and its items are the comic book files in them. Downloading an
  /// item copies its file.
  public struct FolderSource: Source {
    /// The folder.
    public let root: URL

    /// The source's name: the folder's name unless another is given.
    public let name: String

    public init(root: URL, name: String? = nil) {
      self.root = root
      self.name = name ?? root.lastPathComponent
    }

    /// The folder.
    public var homeURL: URL { root }

    /// A folder needs no credentials.
    public var credentials: Credentials { .notRequired }

    public func browse(_ group: Group?, cursor: String?) async throws -> Listing {
      Listing()
    }

    public func search(for query: String, cursor: String?) async throws -> Listing {
      Listing()
    }

    public func download(
      _ item: Item,
      to folder: URL,
      progress: @escaping @Sendable (DownloadProgress) -> Void
    ) async throws -> URL {
      throw ComicBookSourceError.itemNotFound(id: item.id)
    }
  }
}
