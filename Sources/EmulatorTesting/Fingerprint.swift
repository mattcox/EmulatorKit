//
//  Fingerprint.swift
//  EmulatorTesting
//
//  Created by Matt Cox on 07/12/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

/// What a scripted run of a machine produced, boiled down to a few hashes.
///
/// Golden tests compare these against known-good values, so any change in
/// timing, state, picture or sound shows up as a mismatch.
///
public struct ScenarioFingerprint: Sendable, Equatable, CustomStringConvertible {
/// Total CPU cycles executed.
///
	public let totalCycles: UInt64

/// Hash of the machine's state at the end: CPU, memory and so on.
///
	public let state: UInt64

/// Hash of the last video frame.
///
	public let video: UInt64

/// Hash of every audio sample produced.
///
	public let audio: UInt64

/// Initialize a new fingerprint.
///
/// - Parameters:
///   - totalCycles: The total CPU cycles executed.
///   - state: The hash of the machine's state at the end.
///   - video: The hash of the last video frame.
///   - audio: The hash of every audio sample produced.
///
	public init(totalCycles: UInt64, state: UInt64, video: UInt64, audio: UInt64) {
		self.totalCycles = totalCycles
		self.state = state
		self.video = video
		self.audio = audio
	}

	public var description: String {
		"cycles=\(totalCycles) state=\(hex16(state)) video=\(hex16(video)) audio=\(hex16(audio))"
	}
}
