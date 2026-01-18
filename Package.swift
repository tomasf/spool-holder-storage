// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "spool-holder-storage",
    platforms: [.macOS(.v26)],
    dependencies: [
        .package(url: "https://github.com/tomasf/gridfinity-cadova.git", from: "1.0.0"),
        .package(url: "https://github.com/tomasf/Cadova.git", from: "0.4.0"),
    ],
    targets: [
        .executableTarget(
            name: "spool-holder-storage",
            dependencies: [
                .product(name: "Gridfinity", package: "gridfinity-cadova"),
                "Cadova",
            ],
            resources: [
                .copy("resources")
            ],
            swiftSettings: [.interoperabilityMode(.Cxx)]
        ),
    ]
)
