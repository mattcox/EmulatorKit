//
//  MemoryBus.swift
//  EmulatorKit
//
//  Created by Matt Cox on 07/09/2024.
//  Copyright © 2024 Matt Cox. All rights reserved.
//

/// A type that allows reading and writing memory.
///
public protocol MemoryBus {
/// The type for specifying the address of the memory operation.
///
	associatedtype MemoryAddress: ExpressibleByIntegerLiteral
	
/// The type of memory that can be read or written in a memory operation.
///
	associatedtype MemoryValue: Equatable
	
/// Read a single value at the specified memory address.
///
/// - Parameters:
///   - address: The address of the memory to read.
///
/// - Returns: The value at the specified address.
///
	func read(_ address: MemoryAddress) -> MemoryValue
	
/// Write a single value to the specified memory address.
///
/// - Parameters:
///   - address: The address of the memory to read.
///   - value: The value to write to the memory at the specified address.
///
	func write(_ address: MemoryAddress, _ value: MemoryValue)
}
