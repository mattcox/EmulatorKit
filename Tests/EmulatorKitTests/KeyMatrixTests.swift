//
//  KeyMatrixTests.swift
//  EmulatorKitTests
//
//  Created by Matt Cox on 07/12/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

import EmulatorKit
import Testing

@Suite("KeyMatrix")
struct KeyMatrixTests {
	@Test("Every key starts up")
	func startsReleased() {
		let matrix = KeyMatrix(rowCount: 8, columnCount: 5)
		#expect(matrix.columnMask == 0x1F)
		#expect(matrix.rows == Array(repeating: 0x1F, count: 8))
		#expect(matrix.read(selectingRows: 0x00) == 0x1F)
	}

	@Test("A held key reads as clear only in a selected row")
	func selection() {
		var matrix = KeyMatrix(rowCount: 8, columnCount: 5)
		matrix.setKey(row: 2, column: 3, pressed: true)

		#expect(matrix.row(2) == 0x17)
		#expect(matrix.read(selectingRows: 0xFB) == 0x17) // row 2 only
		#expect(matrix.read(selectingRows: 0xFE) == 0x1F) // row 0 only
		#expect(matrix.read(selectingRows: 0x00) == 0x17) // every row
		#expect(matrix.read(selectingRows: 0xFF) == 0x1F) // no rows
	}

	@Test("Keys in different rows combine when both rows are selected")
	func combinesRows() {
		var matrix = KeyMatrix(rowCount: 8, columnCount: 5)
		matrix.setKey(row: 0, column: 0, pressed: true)
		matrix.setKey(row: 7, column: 4, pressed: true)

		#expect(matrix.read(selectingRows: 0x7E) == 0x0E)
		matrix.setKey(row: 0, column: 0, pressed: false)
		#expect(matrix.read(selectingRows: 0x7E) == 0x0F)
	}

	@Test("Restore rejects rows that don't fit")
	func restoreValidates() {
		var matrix = KeyMatrix(rowCount: 2, columnCount: 5)
		let tooFewRows = matrix.restore(rows: [0x1F])
		let extraBits = matrix.restore(rows: [0x1F, 0x3F])
		let valid = matrix.restore(rows: [0x1E, 0x1F])
		#expect(!tooFewRows)
		#expect(!extraBits)
		#expect(valid)
		#expect(matrix.read(selectingRows: 0xFE) == 0x1E)

		matrix.reset()
		#expect(matrix.rows == [0x1F, 0x1F])
	}
}
