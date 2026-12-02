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

    /// How many bytes a download copies between progress reports.
    public let chunkSize: Int

    public init(root: URL, name: String? = nil, pageSize: Int = 100, chunkSize: Int = 1_048_576) {
      precondition(pageSize > 0, "A page needs room for at least one group or item.")
      precondition(chunkSize > 0, "A chunk needs room for at least one byte.")

      self.root = root
      self.name = name ?? root.lastPathComponent
      self.pageSize = pageSize
      self.chunkSize = chunkSize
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
      let (groups, items) = try contents(of: folder, id: group?.id)

      return try page(groups: groups, items: items, cursor: cursor)
    }

    /// Finds the subfolders, then the comic book files, anywhere in the folder, whose names have
    /// every word of `query` in them, ignoring case and accents, each in Finder's order of their
    /// paths.
    ///
    /// A file's name is searched without its extension.
    public func search(for query: String, cursor: String?) async throws -> Listing {
      let words = query.split(whereSeparator: \.isWhitespace).map(String.init)
      guard !words.isEmpty else { return try page(groups: [], items: [], cursor: cursor) }

      let (allGroups, allItems) = try everything(in: root, id: nil)
      let groups = allGroups.filter { Self.name($0.title, hasEvery: words) }.sorted { Self.isInOrder($0.id, $1.id) }
      let items = allItems.filter { Self.name($0.title, hasEvery: words) }.sorted { Self.isInOrder($0.id, $1.id) }

      return try page(groups: groups, items: items, cursor: cursor)
    }

    /// Copies an item's file into a folder, under the same name, a chunk at a time.
    ///
    /// `progress` is called before the first chunk and after each one. When the task is cancelled,
    /// the copy stops, its partial file is removed, and `CancellationError` is thrown.
    public func download(
      _ item: Item,
      to folder: URL,
      progress: @escaping @Sendable (DownloadProgress) -> Void
    ) async throws -> URL {
      let file = try fileURL(for: item)
      let destination = folder.appending(component: file.lastPathComponent)
      let fileManager = FileManager.default

      try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
      guard !fileManager.fileExists(atPath: destination.path(percentEncoded: false)) else {
        throw ComicBookSourceError.destinationExists(destination)
      }

      let totalBytes = try file.resourceValues(forKeys: [.fileSizeKey]).fileSize.map(Int64.init)
      let reader = try FileHandle(forReadingFrom: file)
      defer { try? reader.close() }
      fileManager.createFile(atPath: destination.path(percentEncoded: false), contents: nil)

      do {
        let writer = try FileHandle(forWritingTo: destination)
        defer { try? writer.close() }
        var bytesWritten: Int64 = 0
        progress(DownloadProgress(bytesWritten: bytesWritten, totalBytes: totalBytes))

        while let chunk = try reader.read(upToCount: chunkSize), !chunk.isEmpty {
          try Task.checkCancellation()
          try writer.write(contentsOf: chunk)
          bytesWritten += Int64(chunk.count)
          progress(DownloadProgress(bytesWritten: bytesWritten, totalBytes: totalBytes))
        }
      } catch {
        try? fileManager.removeItem(at: destination)
        throw error
      }

      return destination
    }

    /// The subfolders and comic book files in `folder`, whose ID is `id`, or the root's when `id` is
    /// `nil`, each in Finder's order.
    private func contents(of folder: URL, id: String?) throws -> (groups: [Group], items: [Item]) {
      let urls = try FileManager.default.contentsOfDirectory(
        at: folder,
        includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey],
        options: [.skipsHiddenFiles]
      )
      .sorted { Self.isInOrder($0.lastPathComponent, $1.lastPathComponent) }

      var groups: [Group] = []
      var items: [Item] = []

      for url in urls {
        let childID = [id, url.lastPathComponent].compactMap(\.self).joined(separator: "/")

        if isFolder(url) {
          groups.append(Group(id: childID, title: url.lastPathComponent))
        } else if let item = try item(id: childID, at: url) {
          items.append(item)
        }
      }

      return (groups, items)
    }

    /// The subfolders and comic book files in `folder`, whose ID is `id`, and in all its subfolders.
    private func everything(in folder: URL, id: String?) throws -> (groups: [Group], items: [Item]) {
      var (groups, items) = try contents(of: folder, id: id)

      for group in groups {
        let (subgroups, subitems) = try everything(in: folder.appending(component: group.title), id: group.id)
        groups += subgroups
        items += subitems
      }

      return (groups, items)
    }

    /// Whether `name` has every one of `words` in it, ignoring case and accents.
    private static func name(_ name: String, hasEvery words: [String]) -> Bool {
      words.allSatisfy { name.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
    }

    /// Whether `first` comes before `second` in Finder's order, which counts numbers in names, so
    /// "Saga 2" comes before "Saga 10".
    private static func isInOrder(_ first: String, _ second: String) -> Bool {
      first.localizedStandardCompare(second) == .orderedAscending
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

    /// The comic book file `item` is.
    private func fileURL(for item: Item) throws -> URL {
      guard
        let url = url(for: item.id),
        Self.formats.contains(url.pathExtension.lowercased()),
        FileManager.default.fileExists(atPath: url.path(percentEncoded: false)),
        !isFolder(url)
      else {
        throw ComicBookSourceError.itemNotFound(id: item.id)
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
