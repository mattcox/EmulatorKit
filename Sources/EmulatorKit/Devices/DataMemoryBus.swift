//
//  DataMemoryBus.swift
//  EmulatorKit
//
//  Created by Matt Cox on 02/10/2024.
//  Copyright © 2024 Matt Cox. All rights reserved.
//

import Foundation

/// A Memory Bus backed by the `Data` type.
///
public struct DataMemoryBus<T: BinaryInteger> {
/// The underlying memory for the memory bus.
///
	private var data: Data
	private let size: Int
	
/// Initialize a memory bus of the specified size.
///
/// - Parameters:
///   - size: The size of the memory to allocate.
///
	public init(size: Int) {
		let normalisedSize = max(0, size)
		self.size = normalisedSize
		self.data = Data(repeating: 0, count: normalisedSize)
	}
}

extension DataMemoryBus: MemoryBus {
	public func read(_ address: T) -> UInt8 {
		let index = Int(address)
		precondition(index >= 0 && index < data.count, "Out of bounds memory read")
		return data[index]
	}
	
	public mutating func write(_ address: T, _ value: UInt8) {
		let index = Int(address)
		precondition(index >= 0 && index < data.count, "Out of bounds memory write")
		data[index] = value
	}
}

extension DataMemoryBus: Resettable {
	public mutating func reset() {
		data = Data(repeating: 0, count: size)
	}
}
