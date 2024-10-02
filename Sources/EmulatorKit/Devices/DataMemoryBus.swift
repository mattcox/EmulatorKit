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
	
/// Initialize a memory bus of the specified size.
///
/// - Parameters:
///   - size: The size of the memory to allocate.
///
	public init(size: Int) {
		data = Data(repeating: 0, count: size)
	}
}

extension DataMemoryBus: MemoryBus {
	public func read(_ address: T) -> UInt8 {
		data[Int(address)]
	}
	
	public mutating func write(_ address: T, _ value: UInt8) {
		data[Int(address)] = value
	}
}

extension DataMemoryBus: Resettable {
	public mutating func reset() {
		data.removeAll(keepingCapacity: true)
	}
}
