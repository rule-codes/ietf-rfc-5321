// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-5321",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "IETF RFC 5321",
            targets: ["IETF RFC 5321"]
        ),
        .library(
            name: "IETF RFC 5321 Foundation Integration",
            targets: ["IETF RFC 5321 Foundation Integration"]
        ),
        .library(name: "IETF RFC 5321 RFC 5322", targets: ["IETF RFC 5321 RFC 5322"]),
    ],
    traits: [
        .trait(name: "RFC_5322", description: "Conversions between RFC 5321 addresses and RFC 5322 mailboxes")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1035", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4291", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-791", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(url: "https://github.com/rule-codes/incits-4", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 5321",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 4291", package: "ietf-rfc-4291"),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "INCITS 4", package: "incits-4"),
            ]
        ),
        .target(
            name: "IETF RFC 5321 Foundation Integration",
            dependencies: [
                .target(name: "IETF RFC 5321")
            ]
        ),
        .target(
            name: "IETF RFC 5321 RFC 5322",
            dependencies: [
                .target(name: "IETF RFC 5321"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["RFC_5322"])),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123", condition: .when(traits: ["RFC_5322"])),
                .product(name: "ASCII", package: "ascii", condition: .when(traits: ["RFC_5322"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["RFC_5322"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["RFC_5322"])),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5321 RFC 5322 Tests",
            dependencies: [
                .target(name: "IETF RFC 5321 RFC 5322"),
                .target(name: "IETF RFC 5321"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["RFC_5322"])),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5321 Foundation Integration Tests",
            dependencies: [
                .target(name: "IETF RFC 5321"),
                .target(name: "IETF RFC 5321 Foundation Integration"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5321 Tests",
            dependencies: [
                .target(name: "IETF RFC 5321"),
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Random", package: "random"),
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
