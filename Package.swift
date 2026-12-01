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
            name: "RFC 5321",
            targets: ["RFC 5321"]
        ),
        .library(
            name: "RFC 5321 Foundation Integration",
            targets: ["RFC 5321 Foundation Integration"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/incits-4-1986", branch: "main"),
    ],
    targets: [
        .target(
            name: "RFC 5321",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "INCITS 4 1986", package: "incits-4-1986"),
            ]
        ),
        .target(
            name: "RFC 5321 Foundation Integration",
            dependencies: [
                .target(name: "RFC 5321")
            ]
        ),
        .testTarget(
            name: "RFC 5321 Foundation Integration Tests",
            dependencies: [
                .target(name: "RFC 5321"),
                .target(name: "RFC 5321 Foundation Integration"),
            ]
        ),
        .testTarget(
            name: "RFC 5321 Tests",
            dependencies: [
                .target(name: "RFC 5321"),
                .product(name: "RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "Byte", package: "byte"),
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
