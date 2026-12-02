# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The package's scaffolding: the `ComicBookSource` namespace, scripts, CI, Swift Testing and swift format.
- **`ComicBookSource.Item`**: one comic book file a source has: its stable `id`, `title`, and what else the source knows: `series`, `number`, `year`, `publisher`, `coverURL`, `fileSize` and `format`, such as "cbz".
