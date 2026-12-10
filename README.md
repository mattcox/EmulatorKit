# EmulatorKit

<p align="center">
    <img src="https://img.shields.io/badge/Swift-orange.svg" alt="Swift" />
    <a href="https://swift.org/package-manager">
        <img src="https://img.shields.io/badge/swiftpm-compatible-brightgreen.svg?style=flat" alt="Swift Package Manager" />
    </a>
</p>

Welcome to **EmulatorKit**, a Swift package of small building blocks shared by emulators of 8-bit computers: paged memory, keyboard matrices, exact clock division, and the types a machine hands its host.

The `EmulatorKit` library has no dependency on Foundation and builds in Embedded Swift, so emulators built on it run on microcontrollers as well as desktops.

## What's in the package

| Type | What it does |
|---|---|
| `PagedMemory` | RAM and ROM in fixed-size pages, any of which can be mapped into the slots of a CPU's 64 KB address space, read-only or not. A read is one table lookup and one array index. |
| `KeyMatrix` | A keyboard wired as rows and columns, read by row number or with an active-low row mask, as the ZX Spectrum reads it. |
| `RateConverter` | Divides a fast clock into the ticks of a slower one exactly, carrying the fraction over: CPU T-states into audio samples or host frames, with no drift. |
| `HostFrameBudget` | The CPU cycles to run for each host frame, using `RateConverter`. |
| `FrameBuffer`, `AudioBuffer` | The pictures and sound a machine produces. |
| `Resettable`, `Bus`, `ClockedMachine` | Protocols for devices and machines. |
| `BitSet` | A set of bits in a fixed-width integer. |

`EmulatorTesting` is a separate library of test helpers: FNV-1a hashing of frames and memory, scripted key presses, and scenario fingerprints.

## Usage

### Paged memory

```swift
import EmulatorKit

// Four 16 KB slots: a ROM page and three RAM pages.
var memory = PagedMemory(pageSize: 0x4000, pageCount: 4)
memory.load(romBytes, intoPage: 0)
memory.map(page: 0, toSlot: 0, readOnly: true)
memory.map(page: 1, toSlot: 1)
memory.map(page: 2, toSlot: 2)
memory.map(page: 3, toSlot: 3)

memory.write(0x8000, 0x42)
let value = memory.read(0x8000)
```

An unmapped slot reads as `FF`, as a data bus with nothing driving it usually does, and ignores writes.

### Keyboard matrix

```swift
var keyboard = KeyMatrix(rowCount: 8, columnCount: 5)
keyboard.setKey(row: 6, column: 0, pressed: true)

// The Spectrum selects rows with the high byte of the port address.
let bits = keyboard.read(selectingRows: 0xBF)
```

A bit is clear while its key is held, as the real lines are pulled high and a key press shorts them low.

### Exact clock division

```swift
// A 3.5 MHz CPU makes 79.36... T-states per 44.1 kHz audio sample.
var audio = RateConverter(sourceRate: 3_500_000, targetRate: 44_100)
let cycles = audio.nextInterval()  // 79 or 80, adding up exactly
```

## Documentation

The documentation is at [mattcox.github.io/EmulatorKit](https://mattcox.github.io/EmulatorKit/).

## Installation

EmulatorKit is distributed using the [Swift Package Manager](https://swift.org/package-manager). To install it within another Swift package, add it as a dependency within your `Package.swift` manifest:

```swift
let package = Package(
    // . . .
    dependencies: [
        .package(url: "https://github.com/mattcox/EmulatorKit.git", branch: "main")
    ],
    // . . .
)
```

Import EmulatorKit wherever you'd like to use it:

```swift
import EmulatorKit
```

EmulatorKit requires a Swift 6 toolchain. It depends on [Pack](https://github.com/mattcox/Pack).

## License

EmulatorKit is available under the MIT License. See [LICENSE](LICENSE).
