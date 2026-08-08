// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KTapDomain",
    defaultLocalization: "en",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "KTapDomain", targets: ["KTapDomain"])
    ],
    targets: [
        .target(
            name: "KTapDomain",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "KTapDomainTests",
            dependencies: ["KTapDomain"]
        )
    ]
)
