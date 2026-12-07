//
//  Bus.swift
//  EmulatorKit
//
//  Created by Matt Cox on 02/10/2024.
//  Copyright © 2024 Matt Cox. All rights reserved.
//

/// A type that allows reading and writing values to some external source.
///
public protocol Bus: Resettable {
/// The type for specifying the address of the operation.
///
	associatedtype Address: ExpressibleByIntegerLiteral
	
/// The type of value that can be read or written.
///
	associatedtype Value: Equatable
	
/// Read a single value at the specified address.
///
/// - Parameters:
///   - address: The address to read.
///
/// - Returns: The value at the specified address.
///
	func read(_ address: Address) -> Value
	
/// Write a single value to the specified address.
///
/// - Parameters:
///   - address: The address to write to.
///   - value: The value to write at the specified address.
///
	mutating func write(_ address: Address, _ value: Value)
}
