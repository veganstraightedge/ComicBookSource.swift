// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "ComicBookSource",
  platforms: [
    .macOS(.v27),
    .iOS(.v27),
  ],
  products: [
    .library(
      name: "ComicBookSource",
      targets: ["ComicBookSource"]
    )
  ],
  targets: [
    .target(
      name: "ComicBookSource"
    ),
    .testTarget(
      name: "ComicBookSourceTests",
      dependencies: ["ComicBookSource"],
      resources: [.copy("Fixtures")]
    ),
  ]
)
