//
//  AssembledSource.swift
//  EmulatorKit
//
//  Created by Matt Cox on 29/06/2024.
//  Copyright © 2024 Matt Cox. All rights reserved.
//

/// A type that can be assembled from some source.
///
/// For example, the assembled type may take a series of string and output
/// a completed program.
///
public protocol Assembled {
	associatedtype AssembledSource
	
/// Initialize the assembled type from a source object.
///
/// - Parameters:
///   - source: The source used to initialize the assembled type.
///
	init(_ source: AssembledSource) throws
}
