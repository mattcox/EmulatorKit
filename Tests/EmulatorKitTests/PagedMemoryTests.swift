//
//  PagedMemoryTests.swift
//  EmulatorKitTests
//
//  Created by Matt Cox on 07/12/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

import EmulatorKit
import Testing

@Suite("PagedMemory")
struct PagedMemoryTests {
	@Test("Unmapped slots read 0xFF and ignore writes")
	func unmapped() {
		var memory = PagedMemory(pageSize: 16_384, pageCount: 2)
		#expect(memory.slotCount == 4)
		memory.write(0x1234, 0x56)
		#expect(memory.read(0x1234) == 0xFF)
		#expect(memory.mappedPages == [nil, nil, nil, nil])
	}

	@Test("A page reads and writes through whichever slot it is mapped into")
	func mapping() {
		var memory = PagedMemory(pageSize: 16_384, pageCount: 3)
		memory.map(page: 1, toSlot: 3)
		memory.write(0xC010, 0xAA)
		#expect(memory.read(0xC010) == 0xAA)
		#expect(memory.read(page: 1, offset: 0x10) == 0xAA)

		memory.map(page: 2, toSlot: 3)
		#expect(memory.read(0xC010) == 0x00)

		memory.map(page: 1, toSlot: 0)
		#expect(memory.read(0x0010) == 0xAA, "The same page can appear in another slot")
		#expect(memory.mappedPages == [1, nil, nil, 2])
	}

	@Test("Read-only slots discard writes, but the page itself can still be written directly")
	func readOnly() {
		var memory = PagedMemory(pageSize: 16_384, pageCount: 1)
		memory.load([0x01, 0x02, 0x03], intoPage: 0)
		memory.map(page: 0, toSlot: 0, readOnly: true)
		memory.write(0x0001, 0xEE)
		#expect(memory.read(0x0001) == 0x02)
		memory.write(page: 0, offset: 1, 0xEE)
		#expect(memory.read(0x0001) == 0xEE)
	}

	@Test("Smaller pages make more slots")
	func smallPages() {
		var memory = PagedMemory(pageSize: 8_192, pageCount: 2)
		#expect(memory.slotCount == 8)
		memory.map(page: 1, toSlot: 7)
		memory.write(0xFFFF, 0x42)
		#expect(memory.read(page: 1, offset: 8_191) == 0x42)
	}

	@Test("Pages can be copied out and cleared")
	func copyAndClear() {
		var memory = PagedMemory(pageSize: 256, pageCount: 2)
		memory.load([1, 2, 3, 4], intoPage: 1)
		var buffer = [UInt8](repeating: 0, count: 2)
		memory.copy(page: 1, offset: 1, count: 2, into: &buffer)
		#expect(buffer == [2, 3])
		#expect(Array(memory.bytes(ofPage: 1).prefix(4)) == [1, 2, 3, 4])
		memory.clear(pages: 1..<2)
		#expect(memory.read(page: 1, offset: 0) == 0)
	}
}

@Suite("RateConverter")
struct RateConverterTests {
	@Test("Intervals add up to exactly one second, with no drift")
	func exact() {
		var converter = RateConverter(sourceRate: 3_500_000, targetRate: 60)
		var total = 0
		var sizes: [Int: Int] = [:]
		for _ in 0..<60 {
			let interval = converter.nextInterval()
			total += interval
			sizes[interval, default: 0] += 1
		}
		#expect(total == 3_500_000)
		#expect(sizes == [58_333: 40, 58_334: 20])
		#expect(converter.remainder == 0)
	}

	@Test("A host frame budget pays back overshoot")
	func budgetDebt() {
		var budget = HostFrameBudget(cyclesPerSecond: 600, framesPerSecond: 60)
		let first = budget.nextFrame()
		#expect(first.idealCycles == 10 && first.cycles == 10)
		budget.finish(first, executedCycles: 13)
		let second = budget.nextFrame()
		#expect(second.cycles == 7)
		budget.finish(second, executedCycles: 7)
		#expect(budget.debt == 0)
	}
}

@Suite("IndexedFrame")
struct IndexedFrameTests {
	@Test("A page's bytes can be read in place")
	func pageBytes() {
		var memory = PagedMemory(pageSize: 1_024, pageCount: 2)
		memory.write(page: 1, offset: 5, 0x77)
		let (count, byte) = memory.withBytes(ofPage: 1) { ($0.count, $0[5]) }
		#expect(count == 1_024 && byte == 0x77)
	}

	@Test("Indices become palette colours")
	func conversion() {
		var frame = IndexedFrame(width: 2, height: 2, filledWith: 1)
		frame.pixels[3] = 0
		frame.timestampCycles = 99
		let colours = frame.converted(using: [UInt32(0xFF00_0000), 0xFFFF_FFFF])
		#expect(colours.pixels == [0xFFFF_FFFF, 0xFFFF_FFFF, 0xFFFF_FFFF, 0xFF00_0000])
		#expect(colours.width == 2 && colours.timestampCycles == 99)
	}
}
