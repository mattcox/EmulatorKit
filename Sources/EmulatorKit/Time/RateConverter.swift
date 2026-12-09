//
//  RateConverter.swift
//  EmulatorKit
//
//  Created by Matt Cox on 07/12/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

/// Divides a fast clock into the ticks of a slower one exactly, carrying the
/// fraction over so there is no drift.
///
/// A 3.5 MHz CPU makes 79.36… T-states per 44.1 kHz audio sample, and
/// 58,333.3… per 60 Hz host frame. Asking for the next interval each time
/// gives a mix of the whole numbers either side, which adds up to exactly
/// `sourceRate` source ticks every `targetRate` intervals.
///
public struct RateConverter: Sendable, Equatable {
/// Ticks per second of the fast clock, such as a CPU's T-states.
///
	public let sourceRate: Int

/// Ticks per second of the slow clock, such as audio samples or frames.
///
	public let targetRate: Int

/// The fraction carried over, in units of 1/`targetRate` source ticks.
/// Always less than `targetRate`.
///
	public var remainder: Int

// The whole source ticks in every interval. With `fraction`, an interval
// needs no division, which some processors have no instruction for.
//
	private let wholeTicks: Int

// The source ticks over the whole ones in every interval, in units of
// 1/`targetRate`.
//
	private let fraction: Int

/// Initialize a new converter with nothing carried over.
///
/// - Parameters:
///   - sourceRate: The ticks per second of the fast clock.
///   - targetRate: The ticks per second of the slow clock.
///
	public init(sourceRate: Int, targetRate: Int) {
		precondition(sourceRate > 0 && targetRate > 0, "Rates must be positive")
		self.sourceRate = sourceRate
		self.targetRate = targetRate
		self.remainder = 0
		wholeTicks = sourceRate / targetRate
		fraction = sourceRate % targetRate
	}

/// The number of source ticks until the next target tick.
///
/// - Returns: The source ticks to the next target tick.
///
	public mutating func nextInterval() -> Int {
		remainder += fraction
		var interval = wholeTicks
		while remainder >= targetRate {
			remainder -= targetRate
			interval += 1
		}
		return interval
	}
}

/// How many cycles to run each time the host draws a frame, so a machine runs
/// at its real speed on a host with a different frame rate.
///
/// Machines only stop between instructions, so each run overshoots its budget
/// a little. The overshoot is carried as debt and taken off the next budget,
/// so over time the machine runs exactly `cyclesPerSecond`.
///
public struct HostFrameBudget: Sendable, Equatable {
/// One host frame's worth of cycles.
///
	public struct Frame: Sendable, Equatable {
/// The cycles the frame should take, ignoring debt.
///
		public let idealCycles: Int

/// The cycles to ask the machine to run: the ideal less the debt.
///
		public let cycles: Int
	}

/// Splits a second of cycles into host frames.
///
	public var clock: RateConverter

/// Cycles run beyond the budgets so far (negative if fewer were run).
///
	public var debt: Int

/// Initialize a new budget with no debt.
///
/// - Parameters:
///   - cyclesPerSecond: The machine's clock rate.
///   - framesPerSecond: The host's frame rate.
///
	public init(cyclesPerSecond: Int, framesPerSecond: Int) {
		clock = RateConverter(sourceRate: cyclesPerSecond, targetRate: framesPerSecond)
		debt = 0
	}

/// The next host frame's budget.
///
/// - Returns: The frame's budget.
///
	public mutating func nextFrame() -> Frame {
		let ideal = clock.nextInterval()
		return Frame(idealCycles: ideal, cycles: max(0, ideal - debt))
	}

/// Records how many cycles the machine actually ran for `frame`.
///
/// - Parameters:
///   - frame: The frame from ``nextFrame()``.
///   - executedCycles: The cycles the machine ran.
///
	public mutating func finish(_ frame: Frame, executedCycles: Int) {
		debt += executedCycles - frame.idealCycles
	}
}
