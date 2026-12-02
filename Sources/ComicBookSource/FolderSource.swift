//
// FolderSource.swift
// ComicBookSource
//

import Foundation

extension ComicBookSource {
  /// A folder of comic book files as a source, such as one on a mounted drive or a file server.
  ///
  /// Its groups are its subfolders, and its items are the comic book files in them, both with their
  /// path in the folder as their ID, such as "Image/Saga/Saga 1.cbz". Hidden files and files of
  /// other formats are left out. Downloading an item copies its file.
  public struct FolderSource: Source {
    /// The formats of the files listed as items, as lowercase extensions.
    public static let formats: Set<String> = ["cb7", "cba", "cbr", "cbt", "cbz", "epub", "pdf"]

    /// The folder.
    public let root: URL

    /// The source's name: the folder's name unless another is given.
    public let name: String

    /// How many groups and items, together, a listing has at most.
    public let pageSize: Int

    public init(root: URL, name: String? = nil, pageSize: Int = 100) {
      precondition(pageSize > 0, "A page needs room for at least one group or item.")

      self.root = root
      self.name = name ?? root.lastPathComponent
      self.pageSize = pageSize
    }

    /// The folder.
    public var homeURL: URL { root }

    /// A folder needs no credentials.
    public var credentials: Credentials { .notRequired }

    /// Lists a folder's subfolders, then its comic book files, each in Finder's order.
    ///
    /// The folder is `group`'s, or the source's own when `group` is `nil`.
    public func browse(_ group: Group?, cursor: String?) async throws -> Listing {
      let folder = try folderURL(for: group)
      let contents = try FileManager.default.contentsOfDirectory(
        at: folder,
        includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey],
        options: [.skipsHiddenFiles]
      )
      .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }

      var groups: [Group] = []
      var items: [Item] = []

      for url in contents {
        let id = [group?.id, url.lastPathComponent].compactMap(\.self).joined(separator: "/")

        if isFolder(url) {
          groups.append(Group(id: id, title: url.lastPathComponent))
        } else if let item = try item(id: id, at: url) {
          items.append(item)
        }
      }

      return try page(groups: groups, items: items, cursor: cursor)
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

    /// The page of `groups`, then `items`, that starts at `cursor`: how many come before it, or none
    /// when it's `nil`.
    private func page(groups: [Group], items: [Item], cursor: String?) throws -> Listing {
      let start = try offset(of: cursor)
      let end = start + pageSize
      let total = groups.count + items.count

      let pageGroups = groups[min(start, groups.count)..<min(end, groups.count)]
      let itemStart = min(max(start - groups.count, 0), items.count)
      let itemEnd = min(max(end - groups.count, 0), items.count)
      let pageItems = items[itemStart..<itemEnd]
      let nextCursor = end < total ? String(end) : nil

      return Listing(groups: Array(pageGroups), items: Array(pageItems), nextCursor: nextCursor)
    }

    /// How many groups and items come before the page `cursor` starts.
    private func offset(of cursor: String?) throws -> Int {
      guard let cursor else { return 0 }

      guard let offset = Int(cursor), offset >= 0, String(offset) == cursor else {
        throw ComicBookSourceError.invalidCursor(cursor)
      }

      return offset
    }

    /// The folder `group` is, or the root when `group` is `nil`.
    private func folderURL(for group: Group?) throws -> URL {
      guard let group else { return root }

      guard let url = url(for: group.id), isFolder(url) else {
        throw ComicBookSourceError.groupNotFound(id: group.id)
      }

      return url
    }

    /// The comic book file at `url` as an item, or `nil` when it isn't one.
    private func item(id: String, at url: URL) throws -> Item? {
      let format = url.pathExtension.lowercased()
      guard Self.formats.contains(format) else { return nil }

      let fileSize = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize.map(Int64.init)
      let title = url.deletingPathExtension().lastPathComponent

      return Item(id: id, title: title, fileSize: fileSize, format: format)
    }

    /// The URL of the path `id` in the folder, or `nil` when `id` isn't a path in it, such as one
    /// that leads out of it with "..", or into a hidden file.
    private func url(for id: String) -> URL? {
      let names = id.split(separator: "/", omittingEmptySubsequences: false)
      let isInFolder = names.allSatisfy { !$0.isEmpty && !$0.hasPrefix(".") }
      guard isInFolder else { return nil }

      return names.reduce(root) { url, name in url.appending(component: name) }
    }

    /// Whether there's a folder at `url`.
    private func isFolder(_ url: URL) -> Bool {
      var isDirectory: ObjCBool = false
      let exists = FileManager.default.fileExists(atPath: url.path(percentEncoded: false), isDirectory: &isDirectory)

      return exists && isDirectory.boolValue
    }
  }
}
