// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "MacPreviewStudio",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "MacPreviewStudio", targets: ["MacPreviewPlus"])
    ],
    targets: [
        .executableTarget(
            name: "MacPreviewPlus",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("PDFKit"),
                .linkedFramework("SwiftUI")
            ]
        )
    ]
)
