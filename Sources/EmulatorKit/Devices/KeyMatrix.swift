//
//  KeyMatrix.swift
//  EmulatorKit
//
//  Created by Matt Cox on 07/12/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

/// A keyboard wired as a grid of rows and columns, the way most 8-bit
/// computers read their keys.
///
/// Each row is one byte with a bit per column. A bit is **clear** while its key
/// is held and set while it is up, because the real lines are pulled high and
/// a key press shorts them low.
///
/// Machines that select several rows at once with an active-low mask, such as
/// the ZX Spectrum and ZX81 (the high byte of the port address), read with
/// ``read(selectingRows:)``, which answers from a table rebuilt whenever a key
/// changes. Machines that select one row by number read ``row(_:)``.
///
public struct KeyMatrix: Sendable, Equatable {
/// The most rows the selection mask can address.
///
	public static let maximumRowCount = 8

/// The number of rows.
///
	public let rowCount: Int

/// The bits that are wired to keys in every row.
///
	public let columnMask: UInt8

/// Each row's key bits, clear for held keys.
///
	public private(set) var rows: [UInt8]

// For every possible selection mask, the selected rows ANDed together.
//
	private var selectionLookup: [UInt8]

/// Creates a matrix with every key up.
///
/// - Parameters:
///   - rowCount: The number of rows, 1 to 8.
///   - columnCount: The number of keys in each row, 1 to 8.
///
	public init(rowCount: Int, columnCount: Int) {
		precondition((1...Self.maximumRowCount).contains(rowCount), "A key matrix has 1 to 8 rows")
		precondition((1...8).contains(columnCount), "A key matrix has 1 to 8 columns")
		self.rowCount = rowCount
		self.columnMask = UInt8(truncatingIfNeeded: (1 << columnCount) - 1)
		self.rows = Array(repeating: columnMask, count: rowCount)
		self.selectionLookup = Array(repeating: columnMask, count: 256)
	}

/// One row's key bits, clear for held keys.
///
/// - Parameters:
///   - index: The row.
///
/// - Returns: The row's key bits.
///
	public func row(_ index: Int) -> UInt8 {
		rows[index]
	}

/// The key bits of every row whose bit in `mask` is clear, ANDed together,
/// so a key held in any selected row reads as clear. Selecting no rows
/// reads as every key up.
///
/// - Parameters:
///   - mask: One bit per row, clear to select it.
///
/// - Returns: The key bits, clear for held keys.
///
	public func read(selectingRows mask: UInt8) -> UInt8 {
		selectionLookup[Int(mask)]
	}

/// Presses or releases one key.
///
/// - Parameters:
///   - row: The key's row.
///   - column: The key's column, which is its bit in the row.
///   - pressed: Whether the key is held down.
///
	public mutating func setKey(row: Int, column: Int, pressed: Bool) {
		let bit = UInt8(1) << UInt8(column)
		if pressed {
			rows[row] &= ~bit
		}
		else {
			rows[row] |= bit
		}
		rebuildSelectionLookup()
	}

/// Releases every key.
///
	public mutating func releaseAllKeys() {
		rows = Array(repeating: columnMask, count: rowCount)
		rebuildSelectionLookup()
	}

/// Replaces every row at once, such as when restoring a snapshot. Returns
/// `false`, changing nothing, if there are the wrong number of rows or a
/// row has bits outside ``columnMask``.
///
/// - Parameters:
///   - newRows: The key bits of every row, clear for held keys.
///
/// - Returns: Whether the rows were valid and replaced.
///
	@discardableResult
	public mutating func restore(rows newRows: [UInt8]) -> Bool {
		guard newRows.count == rowCount,
			newRows.allSatisfy({ ($0 & ~columnMask) == 0 })
		else {
			return false
		}
		rows = newRows
		rebuildSelectionLookup()
		return true
	}

// Works out, for every row selection, which columns read as pressed, so a
// read is one lookup.
//
	private mutating func rebuildSelectionLookup() {
		for mask in 0..<256 {
			var keys = columnMask
			for row in 0..<rowCount where (mask & (1 << row)) == 0 {
				keys &= rows[row]
			}
			selectionLookup[mask] = keys
		}
	}
}

extension KeyMatrix: Resettable {
/// Releases every key, as at power-on.
///
	public mutating func reset() {
		releaseAllKeys()
	}
}
