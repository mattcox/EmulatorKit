//
//  Disassembled.swift
//  EmulatorKit
//
//  Created by Matt Cox on 29/06/2024.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

/// A type that can be disassembled into some output.
///
/// For example, the disassembled type may be able to be transformed into
/// a string or sequence of strings.
///
public protocol Disassembled {
	associatedtype DisassembledOutput
	
/// Get the disassembled form of this object.
///
	var disassembled: DisassembledOutput {
		get throws
	}
}
