//
//  SystemState.swift
//  EmulatorKit
//
//  Created by Matt Cox on 26/10/2024.
//  Copyright © 2024 Matt Cox. All rights reserved.
//

public struct SystemState {
	public var state: State = .stopped
	public var flags: Flags = .none

	public enum State : Equatable, Sendable {
		case stopped
		case launching
		case running
		case paused
		case resetting
		case halted
	}
	
	public struct Flags: OptionSet, Equatable, Sendable {
		public let rawValue: Int
		
		static let none: Flags = []
		static let interruptEnabled = Flags(rawValue: 1 << 0)
		static let interruptPending = Flags(rawValue: 1 << 1)
		static let rendering = Flags(rawValue: 1 << 2)
		static let error = Flags(rawValue: 1 << 3)
		
		public init(rawValue: Int) {
			self.rawValue = rawValue
		}
	}
}

extension SystemState: Equatable {

}

extension SystemState: Sendable {

}
