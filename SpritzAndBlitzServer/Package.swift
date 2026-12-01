// swift-tools-version:6.4
import PackageDescription

let package = Package(
    name: "SpritzAndBlitzServer",
    platforms: [
       .macOS("26.2"),
       .iOS("26.2")
    ],
    dependencies: [
        // 💧 A server-side Swift web framework.
        .package(url: "https://github.com/vapor/vapor.git", from: "5.0.0-beta.4"),
        // 📝 Logging in Vapor
        .package(url: "https://github.com/vapor/console-kit.git", from: "5.0.0-beta"),
        // 🗄 An ORM for SQL and NoSQL databases.
        .package(url: "https://github.com/vapor/fluent-kit.git", from: "1.56.0"),
        // 🐘 Fluent driver for Postgres.
        .package(url: "https://github.com/vapor/fluent-postgres-driver.git", from: "2.12.0"),
        // 🤝 DTOs shared with the client.
        .package(path: "../SpritzAndBlitzShared"),
        // 💉 Dependency injection.
        .package(url: "https://github.com/pointfreeco/swift-dependencies.git", from: "1.17.2"),
        // 🎲 Property-based / fuzz testing (tests only).
        .package(url: "https://github.com/doordash-oss/PropertyTestingKit.git", branch: "stableCompatibility"),
        // PropertyTestingKit's swift-collections dependency makes Xcode drop the
        // UnstableContainersPreview trait swift-async-algorithms needs. Re-enable it here.
        .package(url: "https://github.com/apple/swift-collections.git", from: "1.6.0", traits: [.defaults, "UnstableContainersPreview"]),
    ],
    targets: [
        .executableTarget(
            name: "SpritzAndBlitzServer",
            dependencies: [
                .product(name: "FluentKit", package: "fluent-kit"),
                .product(name: "FluentPostgresDriver", package: "fluent-postgres-driver"),
                .product(name: "Vapor", package: "vapor"),
                .product(name: "ConsoleLogger", package: "console-kit"),
                .product(name: "SpritzAndBlitzDTOs", package: "SpritzAndBlitzShared"),
                .product(name: "Dependencies", package: "swift-dependencies"),
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "SpritzAndBlitzServerTests",
            dependencies: [
                .target(name: "SpritzAndBlitzServer"),
                .product(name: "VaporTesting", package: "vapor"),
                .product(name: "PropertyTestingKit", package: "PropertyTestingKit"),
                .product(name: "DequeModule", package: "swift-collections"),
                .product(name: "SpritzAndBlitzDTOs", package: "SpritzAndBlitzShared"),
                .product(name: "Dependencies", package: "swift-dependencies"),
            ],
            swiftSettings: swiftSettings
        )
    ]
)

var swiftSettings: [SwiftSetting] {
    [
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("InferIsolatedConformances"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("SuppressedAssociatedTypesWithDefaults"),
    ]
}
