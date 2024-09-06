//
//  Instruction.swift
//  EmulatorKit
//
//  Created by Matt Cox on 13/08/2024.
//  Copyright © 2024 Matt Cox. All rights reserved.
//

/// A type that can be executed to modify the system state in some way.
///
public protocol Instruction: Sendable {
	associatedtype System
		
/// A label used for identifying the instruction.
///
/// This is mostly useful for debugging purposes, as information such as the
/// opcode being executed can be stored in the label and inspected in a
/// debugger at runtime.
///
	var label: String? { get }
	
/// Execute the instruction.
///
/// - Parameters:
///   - system: The system the instruction will be executed on.
///
/// - Returns: The number of cycles required to execute the instruction.
///
	func execute(on system: System) async throws -> Int
}

public extension Instruction {
	var label: String? {
		nil
	}
}
