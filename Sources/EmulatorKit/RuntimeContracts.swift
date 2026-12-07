//
//  RuntimeContracts.swift
//  EmulatorKit
//
//  Created by Codex on 2026-03-30.
//

/// The result of stepping an emulated machine for some cycle budget.
public struct MachineStepResult {
	/// Number of CPU cycles that were executed while stepping.
	public var cyclesExecuted: Int

	/// Indicates whether an interrupt should be sampled/serviced.
	public var interruptRequested: Bool

	/// Indicates whether a full frame is available to consume.
	public var frameReady: Bool

	/// Number of audio samples produced while stepping.
	public var audioSamplesProduced: Int

	public init(
		cyclesExecuted: Int,
		interruptRequested: Bool = false,
		frameReady: Bool = false,
		audioSamplesProduced: Int = 0
	) {
		self.cyclesExecuted = cyclesExecuted
		self.interruptRequested = interruptRequested
		self.frameReady = frameReady
		self.audioSamplesProduced = audioSamplesProduced
	}
}

extension MachineStepResult: Equatable {

}

extension MachineStepResult: Sendable {

}

#if !hasFeature(Embedded)
extension MachineStepResult: Codable {

}
#endif

/// A machine that can be advanced using deterministic cycle budgets.
public protocol ClockedMachine {
	/// Steps the machine until it consumes some or all of the provided cycle budget.
	///
	/// - Parameters:
	///   - cycleBudget: The maximum number of cycles to execute.
	///
	/// - Returns: Information about the work completed while stepping.
	mutating func step(cycleBudget: Int) throws -> MachineStepResult
}

/// A raw frame buffer produced by an emulated machine.
public struct FrameBuffer<Pixel: Sendable> {
	/// Width of the frame in pixels.
	public var width: Int

	/// Height of the frame in pixels.
	public var height: Int

	/// Pixel data, row-major from top-left to bottom-right.
	public var pixels: [Pixel]

	/// Cycle timestamp when this frame was produced.
	public var timestampCycles: UInt64

	public init(width: Int, height: Int, pixels: [Pixel], timestampCycles: UInt64) {
		self.width = width
		self.height = height
		self.pixels = pixels
		self.timestampCycles = timestampCycles
	}
}

extension FrameBuffer: Equatable where Pixel: Equatable {

}

extension FrameBuffer: Sendable {

}

#if !hasFeature(Embedded)
extension FrameBuffer: Codable where Pixel: Codable {

}
#endif

/// A raw audio buffer produced by an emulated machine.
public struct AudioBuffer<Sample: Sendable> {
	/// The sample rate of the audio data.
	public var sampleRate: Int

	/// Number of channels encoded in the sample data.
	public var channels: Int

	/// Interleaved sample data.
	public var samples: [Sample]

	/// Cycle timestamp when this buffer was produced.
	public var timestampCycles: UInt64

	public init(sampleRate: Int, channels: Int, samples: [Sample], timestampCycles: UInt64) {
		self.sampleRate = sampleRate
		self.channels = channels
		self.samples = samples
		self.timestampCycles = timestampCycles
	}
}

extension AudioBuffer: Equatable where Sample: Equatable {

}

extension AudioBuffer: Sendable {

}

#if !hasFeature(Embedded)
extension AudioBuffer: Codable where Sample: Codable {

}
#endif

/// A machine that can capture and restore state snapshots.
public protocol SnapshotCodableMachine {
	associatedtype Snapshot: Sendable

	/// Creates a complete snapshot of machine state.
	func makeSnapshot() -> Snapshot

	/// Restores a previously captured machine snapshot.
	mutating func restore(snapshot: Snapshot) throws
}
