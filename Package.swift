// swift-tools-version: 5.10

import PackageDescription

let package = Package(
	name: "EmulatorKit",
	platforms: [
		.macOS(.v14),
		.iOS(.v17),
		.tvOS(.v17),
		.macCatalyst(.v17),
		.visionOS(.v1)
	],
	products: [
		.library(
			name: "EmulatorKit",
			targets: [
				"EmulatorKit"
			]
		),
		.library(
			name: "EmulatorTesting",
			targets: [
				"EmulatorTesting"
			]
		),
	],
	dependencies: [
		// Builds the documentation, with `swift package generate-documentation`.
		.package(
			url: "https://github.com/swiftlang/swift-docc-plugin",
			from: Version(1, 4, 0)
		),
		.package(
			url: "https://github.com/mattcox/Pack",
			from: Version(1, 0, 0)
		),
	],
	targets: [
		.target(
			name: "EmulatorKit",
			dependencies: [
				"Pack"
			]
		),
		// Helpers for scripted, deterministic test and benchmark runs of any
		// machine. Desktop only: never linked into embedded builds or the apps.
		.target(
			name: "EmulatorTesting",
			dependencies: [
				"EmulatorKit"
			]
		),
		.testTarget(
			name: "EmulatorKitTests",
			dependencies: [
				"EmulatorKit",
				"EmulatorTesting"
			]
		),
	],
	swiftLanguageVersions: [
		.version("6")
	]
)
