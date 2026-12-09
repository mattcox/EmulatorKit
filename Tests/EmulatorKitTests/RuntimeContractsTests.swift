//
//  RuntimeContractsTests.swift
//  EmulatorKitTests
//
//  Created by Matt Cox on 31/03/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

import EmulatorKit
import Testing

@Suite("Runtime Contracts")
struct RuntimeContractsTests {
// A machine that runs at most `perStepLimit` T-states a step, and reports
// an interrupt every 32 and a frame every 96.
//
	private struct FakeMachine: ClockedMachine {
/// The most T-states a step runs.
///
		let perStepLimit: Int

/// T-states run so far.
///
		var totalCycles: Int = 0

		mutating func step(cycleBudget: Int) throws -> MachineStepResult {
			let cycles = max(0, min(cycleBudget, perStepLimit))
			totalCycles += cycles
			return MachineStepResult(
				cyclesExecuted: cycles,
				interruptRequested: (totalCycles % 32) == 0,
				frameReady: (totalCycles % 96) == 0,
				audioSamplesProduced: cycles / 2
			)
		}
	}

	@Test("Clocked machine consumes budget deterministically")
	func clockedMachineConsumesBudgetDeterministically() throws {
		var machine = FakeMachine(perStepLimit: 12)

		let resultA = try machine.step(cycleBudget: 4)
		#expect(resultA.cyclesExecuted == 4)
		#expect(resultA.audioSamplesProduced == 2)

		let resultB = try machine.step(cycleBudget: 64)
		#expect(resultB.cyclesExecuted == 12)
		#expect(machine.totalCycles == 16)
	}

	@Test("Frame and audio buffers preserve metadata")
	func frameAndAudioBuffersPreserveMetadata() {
		let frame = FrameBuffer<UInt32>(
			width: 2,
			height: 1,
			pixels: [0x00000000, 0xFFFFFFFF],
			timestampCycles: 100
		)
		#expect(frame.width == 2)
		#expect(frame.height == 1)
		#expect(frame.pixels.count == 2)

		let audio = AudioBuffer<Int16>(
			sampleRate: 44_100,
			channels: 2,
			samples: [0, 1000, 0, -1000],
			timestampCycles: 100
		)
		#expect(audio.channels == 2)
		#expect(audio.samples.count == 4)
	}
}
