// swift-tools-version: 5.9
import PackageDescription

let package: Package

#if canImport(AppleProductTypes)
import AppleProductTypes

package = Package(
    name: "CoffeeOotdMap",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .iOSApplication(
            name: "CafeMood",
            targets: ["AppModule"],
            bundleIdentifier: "com.antigravity.CafeMood",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .placeholder(icon: .coffee),
            accentColor: .presetColor(.brown),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown
            ],
            capabilities: [
                .photoLibrary(purposeString: "This app requires access to your photo library to log your OOTD outfits."),
                .locationWhenInUse(purposeString: "This app requires your location to pin coffee shops to the map.")
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: ".",
            resources: [
                .process("Assets.xcassets")
            ]
        )
    ]
)
#else
package = Package(
    name: "CoffeeOotdMap",
    platforms: [
        .iOS(.v17), .macOS(.v14)
    ],
    products: [
        .executable(name: "CoffeeOotdMap", targets: ["AppModule"])
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: ".",
            resources: [
                .process("Assets.xcassets")
            ]
        )
    ]
)
#endif
