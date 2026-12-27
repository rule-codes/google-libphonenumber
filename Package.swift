// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "google-libphonenumber",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Google Libphonenumber", targets: ["Google Libphonenumber"])
    ],
    traits: [
        .trait(name: "Generator", description: "The executable that writes the numbering plans as Swift from the XML of google/libphonenumber")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/google-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3966", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-3166-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-3166-2", branch: "main"),
        .package(url: "https://github.com/rule-codes/itu-t-e-164", branch: "main"),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/w3c-xml", branch: "main"),
    ],
    targets: [
        .target(
            name: "Google Libphonenumber",
            dependencies: [
                .product(name: "Google", package: "google-publications"),
                .product(name: "IETF RFC 3966", package: "ietf-rfc-3966"),
                .product(name: "ISO 3166-1", package: "iso-3166-1"),
                .product(name: "ISO 3166-2", package: "iso-3166-2"),
                .product(name: "ITU T E 164", package: "itu-t-e-164"),
            ]
        ),
        .executableTarget(
            name: "Libphonenumber Generator",
            dependencies: [
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Generator"])),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Generator"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["Generator"])),
                .product(name: "W3C XML", package: "w3c-xml", condition: .when(traits: ["Generator"])),
            ]
        ),
        .testTarget(
            name: "Google Libphonenumber Tests",
            dependencies: [
                .target(name: "Google Libphonenumber")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
