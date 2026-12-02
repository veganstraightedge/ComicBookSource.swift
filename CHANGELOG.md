# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-02

### Added

- The package's scaffolding: the `ComicBookSource` namespace, scripts, CI, Swift Testing and swift format.
- **`ComicBookSource.Item`**: one comic book file a source has: its stable `id`, `title`, and what else the source knows: `series`, `number`, `year`, `publisher`, `coverURL`, `fileSize` and `format`, such as "cbz".
- **`ComicBookSource.Group`**: a place in a source to browse into, such as a folder or a series, with a stable `id` and a `title`.
- **`ComicBookSource.Listing`**: one page of groups and items, and the `nextCursor` where the next page starts, `nil` on the last page.
- **`ComicBookSource.Credentials`**: what a source needs typed in before it can be used: `notRequired`, `apiKey`, `usernameAndPassword` or `token`, with the `fields` to draw a settings form from.
- **`ComicBookSource.CredentialField`**: one field of that form: its `id`, such as "api_key", its `label`, and whether it `isSecret`.
- **`ComicBookSource.DownloadProgress`**: how far along a download is: `bytesWritten`, `totalBytes` when known, and `fractionCompleted`.
- **`ComicBookSourceError`**: `groupNotFound`, `itemNotFound`, `invalidCursor`, `destinationExists` and `unauthorized`, each with a sentence saying what went wrong.
- **`ComicBookSource.Source`**: the protocol each source follows: its `name`, `homeURL` and `credentials`, `browse(_:cursor:)` into its groups a page at a time, `search(for:cursor:)`, and `download(_:to:progress:)` an item into a folder. `browse()`, `browse(_:)`, `search(for:)` and `download(_:to:)` are short for the first page, and for no progress.
- **`ComicBookSource.FolderSource`**: a folder of comic book files as a source, such as one on a mounted drive. It's named for its folder unless given a name, its home is the folder, and it needs no credentials.
- **`FolderSource.browse(_:cursor:)`**: a folder's subfolders as groups, then its comic book files (`FolderSource.formats`: cb7, cba, cbr, cbt, cbz, epub and pdf) as items, each in Finder's order, with their path in the folder as their ID, such as "Image/Saga/Saga 1.cbz". An item has its title, file size and format. Hidden files and other files are left out.
- **`FolderSource(pageSize:)`**: how many groups and items, together, a listing has at most, 100 unless given. Its cursors count what came before, such as "100". A cursor past the end is an empty last page.
- **`FolderSource.search(for:cursor:)`**: the subfolders, then the comic book files, anywhere in the folder, whose names have every word of the query in them, ignoring case and accents, each in Finder's order of their paths. A file's name is searched without its extension. A blank query finds nothing.
- **`FolderSource.download(_:to:progress:)`**: copies an item's file into a folder, making the folder when it isn't there, under the same name, a chunk at a time (`FolderSource(chunkSize:)`, 1 MiB unless given), reporting progress before the first chunk and after each one. It never replaces a file, and when its task is cancelled it stops and removes the partial file.
- **Getting Comic Book Files from Sources** (`doc/comic-book-sources.md`): how to browse, page, search and download, draw a credentials form, and write a source.
