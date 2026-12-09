//
//  EmulatorTestingTests.swift
//  EmulatorKitTests
//
//  Created by Matt Cox on 07/12/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

import EmulatorTesting
import Testing

@Suite("EmulatorTesting")
struct EmulatorTestingTests {
	@Test("FNV-1a matches the published test vector")
	func fnvVector() {
		var hash = FNV1a64()
		hash.add(contentsOf: Array("a".utf8))
		#expect(hash.value == 0xAF63_DC4C_8601_EC8C)
		#expect(hex16(0xAB) == "00000000000000AB")
	}

	@Test("A key script expands to held keys per frame")
	func keyScript() {
		var script = KeyScript<Character>(holdFrames: 2, releaseFrames: 1)
		script.wait(frames: 1)
		script.press("a", "b")
		#expect(script.frameCount == 4)
		#expect(script.keysByFrame() == [[], ["a", "b"], ["a", "b"], []])
	}

	@Test("Held keys report only the changes")
	func heldKeys() {
		var held = HeldKeys<Character>()
		var events: [String] = []
		held.update(to: ["a", "b"], release: { events.append("-\($0)") }, press: { events.append("+\($0)") })
		held.update(to: ["b", "c"], release: { events.append("-\($0)") }, press: { events.append("+\($0)") })
		#expect(events == ["+a", "+b", "-a", "+c"])
	}
}
