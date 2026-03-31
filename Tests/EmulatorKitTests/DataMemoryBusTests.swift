//
//  DataMemoryBusTests.swift
//  EmulatorKitTests
//
//  Created by Codex on 2026-03-30.
//

import EmulatorKit
import Testing

@Suite("DataMemoryBus")
struct DataMemoryBusTests {
	@Test("Reset preserves addressability and clears memory")
	func resetPreservesAddressabilityAndClearsMemory() {
		var bus = DataMemoryBus<UInt16>(size: 4)
		bus.write(0, 0xAA)
		bus.write(1, 0xBB)
		#expect(bus.read(0) == 0xAA)
		#expect(bus.read(1) == 0xBB)

		bus.reset()

		#expect(bus.read(0) == 0x00)
		#expect(bus.read(1) == 0x00)
		bus.write(3, 0xCC)
		#expect(bus.read(3) == 0xCC)
	}
}
