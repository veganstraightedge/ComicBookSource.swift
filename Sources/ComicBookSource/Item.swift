//
// Item.swift
// ComicBookSource
//

import Foundation

extension ComicBookSource {
  /// One comic book file a `Source` has, to list and download.
  ///
  /// It holds what a person needs to pick the right one from a list, and the source's own ID to
  /// download it with `Source.download(_:to:progress:)`. A source fills in what it knows and leaves
  /// the rest `nil`.
  public struct Item: Equatable, Hashable, Sendable, Identifiable {
    /// The source's ID for the file, which stays the same between visits, so it can be kept.
    public let id: String
    /// How the file is listed, such as "Saga 1".
    public let title: String
    /// The series name, as the source writes it.
    public let series: String?
    /// The issue number, as the source writes it.
    public let number: String?
    /// The year the issue came out.
    public let year: Int?
    /// The publisher's name, as the source writes it.
    public let publisher: String?
    /// A picture of the cover, to show in a list.
    public let coverURL: URL?
    /// The file's size in bytes.
    public let fileSize: Int64?
    /// The file's format, as its extension in lowercase without the dot, such as "cbz".
    public let format: String?

    public init(
      id: String,
      title: String,
      series: String? = nil,
      number: String? = nil,
      year: Int? = nil,
      publisher: String? = nil,
      coverURL: URL? = nil,
      fileSize: Int64? = nil,
      format: String? = nil
    ) {
      self.id = id
      self.title = title
      self.series = series
      self.number = number
      self.year = year
      self.publisher = publisher
      self.coverURL = coverURL
      self.fileSize = fileSize
      self.format = format
    }
  }
}
