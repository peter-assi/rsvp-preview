// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "RSVPPreviewReader",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "RSVPPreviewReaderCore",
            targets: ["RSVPPreviewReaderCore"]
        ),
        .executable(
            name: "rsvp-preview-reader",
            targets: ["RSVPPreviewReaderApp"]
        ),
    ],
    targets: [
        .target(
            name: "RSVPPreviewReaderCore"
        ),
        .executableTarget(
            name: "RSVPPreviewReaderApp",
            dependencies: ["RSVPPreviewReaderCore"],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("ApplicationServices"),
                .linkedFramework("Carbon"),
                .linkedFramework("PDFKit"),
                .linkedFramework("Vision"),
            ]
        ),
        .testTarget(
            name: "RSVPPreviewReaderCoreTests",
            dependencies: ["RSVPPreviewReaderCore"]
        ),
    ]
)
