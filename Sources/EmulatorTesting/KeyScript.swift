//
//  KeyScript.swift
//  EmulatorTesting
//
//  Copyright © 2026 Matt Cox. All rights reserved.
//

/// A scripted sequence of key presses, measured in host frames, so a run of a
/// machine types the same thing at the same moments every time.
///
/// `Key` is the machine's own key type. Machines add their own helpers, such
/// as typing text, in an extension constrained to their key type.
public struct KeyScript<Key: Hashable & Sendable>: Sendable {
	/// One thing that happens on the keyboard.
	public enum Step: Sendable {
		/// Hold these keys together, then release them all.
		case press([Key])

		/// Do nothing for this many host frames.
		case wait(frames: Int)
	}

	/// How long each key press is held, in host frames.
	public var holdFrames: Int

	/// How long the keyboard stays idle after each key press, in host frames.
	public var releaseFrames: Int

	public private(set) var steps: [Step]

	public init(holdFrames: Int = 4, releaseFrames: Int = 4, _ steps: [Step] = []) {
		self.holdFrames = holdFrames
		self.releaseFrames = releaseFrames
		self.steps = steps
	}

	/// The total number of host frames the script takes.
	public var frameCount: Int {
		steps.reduce(0) { total, step in
			switch step {
				case .press:
					return total + holdFrames + releaseFrames
				case .wait(let frames):
					return total + frames
			}
		}
	}

	/// Expands the script into the set of keys held down on each host frame.
	public func keysByFrame() -> [[Key]] {
		var frames: [[Key]] = []
		frames.reserveCapacity(frameCount)
		for step in steps {
			switch step {
				case .press(let keys):
					frames.append(contentsOf: repeatElement(keys, count: holdFrames))
					frames.append(contentsOf: repeatElement([], count: releaseFrames))
				case .wait(let count):
					frames.append(contentsOf: repeatElement([], count: count))
			}
		}
		return frames
	}

	public mutating func wait(frames: Int) {
		steps.append(.wait(frames: frames))
	}

	public mutating func press(_ keys: Key...) {
		steps.append(.press(keys))
	}

	public mutating func press(_ keys: [Key]) {
		steps.append(.press(keys))
	}
}

/// Tracks which keys are held so a script can be replayed as key-down and
/// key-up events.
public struct HeldKeys<Key: Hashable & Sendable>: Sendable {
	private var held: [Key] = []

	public init() {
	}

	/// Moves from the keys held now to `wanted`, calling `release` for each key
	/// let go and then `press` for each newly held key.
	public mutating func update(to wanted: [Key], release: (Key) -> Void, press: (Key) -> Void) {
		for key in held where !wanted.contains(key) {
			release(key)
		}
		for key in wanted where !held.contains(key) {
			press(key)
		}
		held = wanted
	}
}
