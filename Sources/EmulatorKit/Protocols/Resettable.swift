//
//  Resettable.swift
//  EmulatorKit
//
//  Created by Matt Cox on 02/10/2024.
//  Copyright © 2024 Matt Cox. All rights reserved.
//

/// A type that can reset, reverting it to some default state.
///
public protocol Resettable {
/// Reset the type returning it to some default state.
///
	mutating func reset()
}
