# Getting Comic Book Files from Sources

`ComicBookSource.Source` is how comic book files, such as .cbz, are browsed, searched and downloaded from somewhere else: a website, a server, or a folder on a mounted drive. This package defines it, with `FolderSource` built in, and each other place has its own package that implements it, depending only on this one.

It's the file-fetching twin of [ComicInfo.swift](https://github.com/veganstraightedge/ComicInfo.swift)'s `ComicInfo.MetadataSource`, which looks up a comic's details.

## Browsing

```swift
import ComicBookSource

let source = ComicBookSource.FolderSource(root: URL(filePath: "/Volumes/Shop/Comics"))

let top = try await source.browse()             // the top level's first page
let image = try await source.browse(top.groups[0])
```

- A `Listing` is one page: `groups` to browse into, such as folders, publishers or series, then `items` to download.
- An `Item` is one comic book file: its `id`, `title`, and what else the source knows: `series`, `number`, `year`, `publisher`, `coverURL`, `fileSize` and `format`, such as "cbz". Whatever the source doesn't know is `nil`.
- A `Group`'s and an `Item`'s `id` stay the same between visits, so they can be kept, such as to open a group again later.

## Pages

A listing comes a page at a time. While its `nextCursor` isn't `nil`, hand it back to the same call for the next page:

```swift
var listing = try await source.browse(group, cursor: nil)
var items = listing.items

while let cursor = listing.nextCursor {
  listing = try await source.browse(group, cursor: cursor)
  items += listing.items
}
```

A cursor means something only to the source that gave it out, for the same group or query.

## Searching

```swift
let found = try await source.search(for: "saga")
```

What a search matches depends on the source. `FolderSource` matches names that have every word of the query in them, ignoring case and accents.

## Downloading

```swift
let file = try await source.download(item, to: inbox) { progress in
  print(progress.fractionCompleted ?? 0)  // nil when the source doesn't know the file's size
}
```

The folder is made when it isn't there. A download never replaces a file: it throws `ComicBookSourceError.destinationExists` instead. Cancelling its task stops it.

## Credentials

Some sources need a person to type something in first, such as an API key. `credentials` says what, and its `fields` are what to draw a settings form from:

```swift
for field in source.credentials.fields {
  // field.id, such as "api_key", to keep its value under
  // field.label, such as "API key"
  // field.isSecret: hide it on screen, and keep it in the keychain
}
```

What's typed in is handed to the source's own initializer, such as `SomeSource(apiKey: apiKey)`.

## Errors

`ComicBookSourceError` is `groupNotFound`, `itemNotFound`, `invalidCursor`, `destinationExists` or `unauthorized`, for credentials the source refused or needs. A source may throw its own errors too, such as for a network failure.

## Credit

Show `source.name`, linked to `source.homeURL`, wherever what a source lists appears.

## Writing a source

Make a package that depends only on this one, and conform to `ComicBookSource.Source`:

- `name` and `homeURL`: for the credit.
- `credentials`: what a person needs to type in first. Take the values in the source's initializer.
- `browse(_:cursor:)`: the top level when the group is `nil`. Give each group and item an ID that stays the same between visits. Throw `groupNotFound` for a group the source doesn't have.
- `search(for:cursor:)`: what the source finds for a query.
- Paging, in both: return at most a page, with a `nextCursor` when there's more, and `nil` on the last page. Throw `invalidCursor` for a cursor the source didn't give out.
- `download(_:to:progress:)`: write the item's file into the folder, making it when it isn't there, and return its URL. Call `progress` as the file is written, and at least once when it's done. Throw `destinationExists` rather than replace a file, and `itemNotFound` for an item the source doesn't have. Stop when the task is cancelled, and remove the partial file.
- Throw `unauthorized` when the source refuses its credentials.
- Test with real fixture files, never the live network.
