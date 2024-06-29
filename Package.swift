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
	],
	dependencies: [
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
		.testTarget(
			name: "EmulatorKitTests",
			dependencies: [
				"EmulatorKit"
			]
		),
	],
	swiftLanguageVersions: [
		.version("6")
	]
)
