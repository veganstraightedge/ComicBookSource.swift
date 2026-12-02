# TODO

## TODO

- An OPDS source, once OPDS.swift exists, as its own package: OPDS is the universal plugin.
- Fill in an item's series, number and year in `FolderSource` from its file name, once ComicInfo.swift has a filename parser, without this package depending on ComicInfo.swift (such as a closure handed to `FolderSource`).
- A way for an app to check credentials before saving them, such as `validateCredentials()`, if adapters need it.

## Decisions to review

- Names: the module and a namespace enum are both `ComicBookSource`, as ComicInfo.swift does. The protocol is `ComicBookSource.Source`, the built-in source `ComicBookSource.FolderSource`, and the error type is top-level `ComicBookSourceError`, like `ComicInfoError`, since a nested `ComicBookSource.Error` would shadow Swift's `Error` inside the namespace.
- Credentials: the source only describes what it needs (`Credentials` with `fields` for a settings form). The values are handed to each adapter's own initializer, as the metadata sources take their tokens, not through the protocol. The "none" case is `notRequired`, not `none`, so it can't be confused with `Optional.none`. Field IDs are snake_case ("api_key") so the Swift and Ruby libraries keep values under the same keys.
- Paging: one opaque `String` cursor in `Listing.nextCursor`, handed back to the same call. Groups and items share one page, groups first.
- `browse` takes a `Group?` (`nil` for the top level), not a path string, mirroring how `MetadataSource.issue(for:)` takes a `Match`. A group can be rebuilt from a kept ID.
- Progress: a `@Sendable` closure, `@escaping` so adapters can hand it to `URLSession` delegates, rather than an `AsyncStream`. It's called at least once, when the download is done. The short form `download(_:to:)` reports none.
- Downloads never replace a file: they throw `destinationExists` rather than overwrite or pick a new name such as "Saga 1 2.cbz". The destination folder is made when it isn't there. `FolderSource` checks for a file there before creating its copy, so a file appearing in between could be overwritten; the Ruby gem opens its copy exclusively instead.
- `search` is required of every source. A source that can't search would return an empty listing.
- `Item`, `Group` and `Listing` aren't `Codable`, matching `ComicInfo.Match`.
- `FolderSource`:
  - Items are files with the extensions cb7, cba, cbr, cbt, cbz, epub and pdf (`FolderSource.formats`), whether or not ComicBook.swift reads them yet. Hidden files and folders are left out.
  - IDs are paths relative to the folder with "/" separators. IDs with empty, ".", ".." or hidden components are refused, so nothing outside the folder can be listed or copied. Symbolic links inside the folder are followed.
  - Search matches every whitespace-separated word of the query, ignoring case and accents, against folder names and file names without their extensions. Results are sorted by their paths in Finder's order (`localizedStandardCompare`); the Ruby gem uses its own natural sort, which agrees on the fixtures but may differ on exotic names.
  - Items carry only title, file size and format; series, number, year and publisher are left `nil` rather than guessed from names.
  - `pageSize` (100) and `chunkSize` (1 MiB) are initializer arguments.
- Left out the `ApproachableConcurrency` upcoming feature `swift package init` adds, to match the sibling packages' manifests.
