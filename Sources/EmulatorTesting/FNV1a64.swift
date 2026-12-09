//
//  FNV1a64.swift
//  EmulatorTesting
//
//  Created by Matt Cox on 07/12/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

/// A 64-bit FNV-1a hash, for fingerprinting machine state, video and audio
/// cheaply. Not cryptographic: it only has to notice that something changed.
///
/// Everything is `@inlinable` so callers in other modules get specialised,
/// inlined code; otherwise hashing every audio sample would skew benchmarks.
///
@frozen
public struct FNV1a64: Sendable {
/// The hash so far.
///
	@inlinable
	public var value: UInt64 {
		state
	}

/// The hash so far, which ``value`` exposes.
///
	@usableFromInline
	var state: UInt64

/// Initialize a new hash of no bytes.
///
	@inlinable
	public init() {
		state = 0xCBF2_9CE4_8422_2325
	}

/// Adds one byte.
///
/// - Parameters:
///   - byte: The byte to add.
///
	@inlinable
	public mutating func add(_ byte: UInt8) {
		state ^= UInt64(byte)
		state &*= 0x0000_0100_0000_01B3
	}

/// Adds a flag, as the byte 1 or 0.
///
/// - Parameters:
///   - flag: The flag to add.
///
	@inlinable
	public mutating func add(_ flag: Bool) {
		add(flag ? UInt8(1) : UInt8(0))
	}

/// Adds an integer's bytes, least significant first.
///
/// - Parameters:
///   - integer: The integer, added a byte at a time, least significant first.
///
	@inlinable
	public mutating func add<T: FixedWidthInteger>(_ integer: T) {
		for shift in stride(from: 0, to: T.bitWidth, by: 8) {
			add(UInt8(truncatingIfNeeded: integer >> shift))
		}
	}

/// Adds each integer's bytes in turn, least significant first.
///
/// - Parameters:
///   - integers: The integers to add.
///
	@inlinable
	public mutating func add<S: Sequence>(contentsOf integers: S) where S.Element: FixedWidthInteger {
		for integer in integers {
			add(integer)
		}
	}
}

/// A 64-bit value as 16 upper-case hex digits, zero padded.
///
/// - Parameters:
///   - value: The value.
///
/// - Returns: The hex.
///
public func hex16(_ value: UInt64) -> String {
	let digits = String(value, radix: 16, uppercase: true)
	return String(repeating: "0", count: 16 - digits.count) + digits
}
