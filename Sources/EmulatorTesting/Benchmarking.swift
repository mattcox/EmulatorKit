//
//  Benchmarking.swift
//  EmulatorTesting
//
//  Created by Matt Cox on 07/12/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

import EmulatorKit

/// Runs `body` `repeats` times and keeps the fastest, which is the run least
/// disturbed by whatever else the machine was doing.
///
/// - Returns: The fastest run's wall time in seconds, and its result.
///
/// - Parameters:
///   - repeats: The number of runs, at least 1.
///   - body: The work to time.
///
/// - Throws: Whatever `body` throws.
///
public func fastest<T>(of repeats: Int, _ body: () throws -> T) rethrows -> (seconds: Double, value: T) {
	precondition(repeats > 0, "Run at least once")
	var best = Double.infinity
	var value: T?
	for _ in 0..<repeats {
		let start = ContinuousClock.now
		value = try body()
		let elapsed = start.duration(to: .now)
		let seconds = Double(elapsed.components.seconds) + Double(elapsed.components.attoseconds) / 1e18
		best = min(best, seconds)
	}
	return (best, value!)
}

/// A frame of `0x00RRGGBB` pixels as a binary PPM (P6) image, which almost
/// any image viewer opens.
///
/// - Parameters:
///   - frame: The frame.
///
/// - Returns: The image file's bytes.
///
public func ppmBytes(of frame: FrameBuffer<UInt32>) -> [UInt8] {
	var bytes = Array("P6\n\(frame.width) \(frame.height)\n255\n".utf8)
	bytes.reserveCapacity(bytes.count + frame.pixels.count * 3)
	for pixel in frame.pixels {
		bytes.append(UInt8(truncatingIfNeeded: pixel >> 16))
		bytes.append(UInt8(truncatingIfNeeded: pixel >> 8))
		bytes.append(UInt8(truncatingIfNeeded: pixel))
	}
	return bytes
}
