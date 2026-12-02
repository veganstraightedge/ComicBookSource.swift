# ComicBookSource.swift

Browses, searches and downloads comic book files, such as .cbz, from sources: websites, servers, or folders.

`ComicBookSource.Source` is the protocol each source follows, and `ComicBookSource.FolderSource`, a folder as a source, is built in. Every other source is its own package that depends only on this one. See [Getting Comic Book Files from Sources](doc/comic-book-sources.md).

It's the file-fetching twin of [ComicInfo.swift](https://github.com/veganstraightedge/ComicInfo.swift)'s `MetadataSource`, and the Swift counterpart of [comicbook_source](https://github.com/veganstraightedge/comicbook_source).

## Installation

```swift
dependencies: [
  .package(url: "https://github.com/veganstraightedge/ComicBookSource.swift.git", from: "0.1.0")
]
```

## Usage

```swift
import ComicBookSource

let source = ComicBookSource.FolderSource(root: URL(filePath: "/Volumes/Shop/Comics"))

let top = try await source.browse()                    // first page of the top level
let saga = try await source.browse(top.groups[0])     // into a group
let found = try await source.search(for: "saga 1")
let file = try await source.download(found.items[0], to: inbox) { progress in
  print(progress.fractionCompleted ?? 0)
}
```

- `browse(_:cursor:)` lists a group's `groups`, then its `items`, a page at a time. While a listing's `nextCursor` isn't `nil`, hand it back for the next page.
- An `Item` has a stable `id`, a `title`, and what else the source knows: `series`, `number`, `year`, `publisher`, `coverURL`, `fileSize` and `format`.
- `credentials` is `notRequired`, `apiKey`, `usernameAndPassword` or `token`, with the `fields` to draw a settings form from.
- `download(_:to:progress:)` writes the file into a folder and returns its URL. It never replaces a file.
- Failures throw `ComicBookSourceError`: `groupNotFound`, `itemNotFound`, `invalidCursor`, `destinationExists` or `unauthorized`.

### FolderSource

A folder of comic book files, such as one on a mounted drive or a file server:

- Its groups are its subfolders, and its items are its comic book files (`FolderSource.formats`: cb7, cba, cbr, cbt, cbz, epub and pdf), each in Finder's order, with its path in the folder as its ID, such as "Image/Saga/Saga 1.cbz". Hidden files and other files are left out.
- An item has its title (its file name without the extension), file size and format.
- `search(for:)` finds subfolders, then files, anywhere in the folder, whose names have every word of the query in them, ignoring case and accents.
- `download(_:to:progress:)` copies the file, a chunk at a time, reporting progress after each.
- `pageSize:` is how many groups and items a listing has at most, 100 unless given.

## Requirements

- Swift 6.4+
- macOS 27+ or iOS 27+

## Development

```sh
script/test     # swift test
script/lint     # swift format lint --strict
script/format   # swift format --in-place
```

The tests browse, search and download from a real folder of comic book files in `Tests/ComicBookSourceTests/Fixtures/Library/`, with no network.

## License

[MIT](LICENSE.md)
