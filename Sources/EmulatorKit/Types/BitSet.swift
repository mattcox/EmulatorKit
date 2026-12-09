//
//  BitSet.swift
//  EmulatorKit
//
//  Created by Matt Cox on 08/06/2024.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

#if canImport(Pack)
import Pack
#endif

/// A type that allows easy manipulation and access of bits in a generic
/// type.
///
@frozen
public struct BitSet<T: FixedWidthInteger & ExpressibleByIntegerLiteral> {
/// The wrapped type whose bits will be manipulated.
///
	public var value: T
	
/// Initialize the bit set with the specified underying type.
///
/// - Parameters:
///   - value: The wrapped type whose bits will be manipulated.
///
	@inlinable
	public init(_ value: T) {
		self.value = value
	}
	
/// Get and set individual bits specified by index.
///
/// For example, the individual bits in an 8 bit value can be manipulated.
/// ```swift
/// print(BitSet<UInt8>(0b00000010)[0])  // "False"
/// print(BitSet<UInt8>(0b00000010)[1])  // "True"
///
/// var bits = BitSet<UInt8>(0b00000010)
/// bits[2] = true
/// print(bits)  // "0b00000110"
/// ```
///
/// - Parameters:
///   - index: The index of the bit to access.
///
/// - Returns: Whether the bit is set.
///
	@inlinable
	public subscript(index: Int) -> Bool {
		get {
			precondition(index >= 0 && index < T.bitWidth, "Specified bit is out of bounds")
			return (value >> index) & 1 != 0
		}
		set(newValue) {
			precondition(index >= 0 && index < T.bitWidth, "Specified bit is out of bounds")
			let mask: T = 1 << index
			value = newValue ? (value | mask) : (value & ~mask)
		}
	}
}

extension BitSet {
/// Checks if the BitSet has parity.
///
/// Parity would indicate an even number of set bits.
///
	@inlinable
	public var hasParity: Bool {
		value.nonzeroBitCount % 2 == 0
	}
}

#if !hasFeature(Embedded)
// Codable is desktop only: Embedded Swift doesn't have it.
//
extension BitSet: Decodable where T: Decodable {
	@inlinable
	public init(from decoder: Decoder) throws {
		self.value = try decoder.singleValueContainer().decode(T.self)
	}
}

extension BitSet: Encodable where T: Encodable {
	@inlinable
	public func encode(to encoder: Encoder) throws {
		var container = encoder.singleValueContainer()
		try container.encode(self.value)
	}
}
#endif

extension BitSet: Equatable {
	@inlinable
	public static func == (lhs: Self, rhs: Self) -> Bool {
		lhs.value == rhs.value
	}
}

extension BitSet: ExpressibleByIntegerLiteral {
	public typealias IntegerLiteralType = T.IntegerLiteralType
	
	@inlinable
	public init(integerLiteral value: T.IntegerLiteralType) {
		self.value = T(integerLiteral: value)
	}
}

extension BitSet: FixedWidthInteger {
	public typealias Magnitude = T.Magnitude
	public typealias Words = T.Words
	
	@inlinable
	public static var max: BitSet<T> {
		BitSet(T.max)
	}
	
	@inlinable
	public static var min: BitSet<T> {
		BitSet(T.min)
	}
	
	@inlinable
	public func addingReportingOverflow(_ rhs: BitSet<T>) -> (partialValue: BitSet<T>, overflow: Bool) {
		let result = self.value.addingReportingOverflow(rhs.value)
		return (partialValue: BitSet(result.partialValue), overflow: result.overflow)
	}
	
	@inlinable
	public func subtractingReportingOverflow(_ rhs: BitSet<T>) -> (partialValue: BitSet<T>, overflow: Bool) {
		let result = self.value.subtractingReportingOverflow(rhs.value)
		return (partialValue: BitSet(result.partialValue), overflow: result.overflow)
	}
	
	@inlinable
	public func multipliedReportingOverflow(by rhs: BitSet<T>) -> (partialValue: BitSet<T>, overflow: Bool) {
		let result = self.value.multipliedReportingOverflow(by: rhs.value)
		return (partialValue: BitSet(result.partialValue), overflow: result.overflow)
	}
	
	@inlinable
	public func dividedReportingOverflow(by rhs: BitSet<T>) -> (partialValue: BitSet<T>, overflow: Bool) {
		let result = self.value.dividedReportingOverflow(by: rhs.value)
		return (partialValue: BitSet(result.partialValue), overflow: result.overflow)
	}
	
	@inlinable
	public func remainderReportingOverflow(dividingBy rhs: BitSet<T>) -> (partialValue: BitSet<T>, overflow: Bool) {
		let result = self.value.remainderReportingOverflow(dividingBy: rhs.value)
		return (partialValue: BitSet(result.partialValue), overflow: result.overflow)
	}
	
	@inlinable
	public var nonzeroBitCount: Int {
		self.value.nonzeroBitCount
	}
	
	@inlinable
	public var leadingZeroBitCount: Int {
		self.value.leadingZeroBitCount
	}
	
	@inlinable
	public var byteSwapped: BitSet<T> {
		BitSet(self.value.byteSwapped)
	}
	
	@inlinable
	public static func + (lhs: BitSet<T>, rhs: BitSet<T>) -> BitSet<T> {
		BitSet(lhs.value + rhs.value)
	}
	
	@inlinable
	public static func &+ (lhs: BitSet<T>, rhs: BitSet<T>) -> BitSet<T> {
		BitSet(lhs.value &+ rhs.value)
	}
	
	@inlinable
	public static var bitWidth: Int {
		T.bitWidth
	}
	
	@inlinable
	public func dividingFullWidth(_ dividend: (high: BitSet<T>, low: T.Magnitude)) -> (quotient: BitSet<T>, remainder: BitSet<T>) {
		let result = self.value.dividingFullWidth((high: dividend.high.value, low: dividend.low))
		return (quotient: BitSet(result.quotient), remainder: BitSet(result.remainder))
	}
	
	@inlinable
	public static var isSigned: Bool {
		T.isSigned
	}
	
	@inlinable
	public var words: T.Words {
		self.value.words
	}
	
	@inlinable
	public var trailingZeroBitCount: Int {
		self.value.trailingZeroBitCount
	}
	
	@inlinable
	public static func / (lhs: BitSet<T>, rhs: BitSet<T>) -> BitSet<T> {
		BitSet(lhs.value / rhs.value)
	}
	
	@inlinable
	public static func % (lhs: BitSet<T>, rhs: BitSet<T>) -> BitSet<T> {
		BitSet(lhs.value % rhs.value)
	}
	
	@inlinable
	public static func %= (lhs: inout BitSet<T>, rhs: BitSet<T>) {
		lhs.value %= rhs.value
	}
	
	@inlinable
	public static func * (lhs: BitSet<T>, rhs: BitSet<T>) -> BitSet<T> {
		BitSet(lhs.value * rhs.value)
	}
	
	@inlinable
	public static func &* (lhs: BitSet<T>, rhs: BitSet<T>) -> BitSet<T> {
		BitSet(lhs.value &* rhs.value)
	}
	
	@inlinable
	public static func &= (lhs: inout BitSet<T>, rhs: BitSet<T>) {
		lhs.value &= rhs.value
	}
	
	@inlinable
	public static func |= (lhs: inout BitSet<T>, rhs: BitSet<T>) {
		lhs.value |= rhs.value
	}
	
	@inlinable
	public static func ^= (lhs: inout BitSet<T>, rhs: BitSet<T>) {
		lhs.value ^= rhs.value
	}
	
	@inlinable
	public static func >> <RHS>(lhs: BitSet<T>, rhs: RHS) -> BitSet<T> where RHS : BinaryInteger {
		BitSet(lhs.value >> rhs)
	}
	
	@inlinable
	public static func &>> <RHS>(lhs: BitSet<T>, rhs: RHS) -> BitSet<T> where RHS : BinaryInteger {
		BitSet(lhs.value &>> rhs)
	}
	
	@inlinable
	public static func << <RHS>(lhs: BitSet<T>, rhs: RHS) -> BitSet<T> where RHS : BinaryInteger {
		BitSet(lhs.value << rhs)
	}
	
	@inlinable
	public static func &<< <RHS>(lhs: BitSet<T>, rhs: RHS) -> BitSet<T> where RHS : BinaryInteger {
		BitSet(lhs.value &<< rhs)
	}
	
	@inlinable
	public var magnitude: T.Magnitude {
		self.value.magnitude
	}
	
	@inlinable
	public static func - (lhs: BitSet<T>, rhs: BitSet<T>) -> BitSet<T> {
		BitSet(lhs.value - rhs.value)
	}
	
	@inlinable
	public static func &- (lhs: BitSet<T>, rhs: BitSet<T>) -> BitSet<T> {
		BitSet(lhs.value &- rhs.value)
	}
	
	@inlinable
	public init<Value>(_truncatingBits source: Value) where Value : BinaryInteger {
		self.value = T(source)
	}
	
	@inlinable
	public init<Value>(_ source: Value) where Value : BinaryInteger {
		self.value = T(source)
	}
	
	@inlinable
	public init?<Value>(exactly source: Value) where Value : BinaryInteger {
		guard let value = T(exactly: source) else {
			return nil
		}
		
		self.value = value
	}
	
	@inlinable
	public static func *= (lhs: inout BitSet<T>, rhs: BitSet<T>) {
		lhs.value *= rhs.value
	}
	
	@inlinable
	public static func /= (lhs: inout BitSet<T>, rhs: BitSet<T>) {
		lhs.value /= rhs.value
	}
}


extension BitSet: RawRepresentable {
	@inlinable
	public var rawValue: T {
		get {
			value
		}
		set {
			value = newValue
		}
	}
	
	@inlinable
	public init(rawValue: T) {
		self.value = rawValue
	}
}

extension BitSet: Sendable where T: Sendable {
	
}

extension BitSet: SetAlgebra {
	@inlinable
	public func contains(_ member: BitSet<T>) -> Bool {
		(self.value & member.value) != 0
	}
	
	@inlinable
	public func union(_ other: BitSet<T>) -> BitSet<T> {
		BitSet(self.value | other.value)
	}
	
	@inlinable
	public func intersection(_ other: BitSet<T>) -> BitSet<T> {
		BitSet(self.value & other.value)
	}
	
	@inlinable
	public func symmetricDifference(_ other: BitSet<T>) -> BitSet<T> {
		BitSet(self.value ^ other.value)
	}
	
	@discardableResult
	@inlinable
	public mutating func insert(_ newMember: BitSet<T>) -> (inserted: Bool, memberAfterInsert: BitSet<T>) {
		let insert = (self.value & newMember.value) == 0
		if insert {
			self.value |= newMember.value
		}
		return (inserted: insert, memberAfterInsert: newMember)
	}
	
	@discardableResult
	@inlinable
	public mutating func remove(_ member: BitSet<T>) -> BitSet<T>? {
		let matching = self.value & member.value
		if matching == .zero {
			return nil
		}
		
		self.value &= ~matching
		
		return BitSet(matching)
	}
	
	@inlinable
	public mutating func update(with newMember: BitSet<T>) -> BitSet<T>? {
		let matching = self.value & newMember.value
		self |= newMember
		return matching != .zero ? BitSet(matching) : nil
	}
	
	@inlinable
	public mutating func formUnion(_ other: BitSet<T>) {
		self.value |= other.value
	}
	
	@inlinable
	public mutating func formIntersection(_ other: BitSet<T>) {
		self.value &= other.value
	}
	
	@inlinable
	public mutating func formSymmetricDifference(_ other: BitSet<T>) {
		self.value ^= other.value
	}
}

#if canImport(Pack)
// Pack serialisation is desktop only: Pack needs Foundation, which Embedded
// Swift builds don't have.
//
extension BitSet: Packable where T: Packable {
	@inlinable
	public func pack(to packer: inout Pack.Packer) throws {
		try packer.pack(self.value)
	}
}

extension BitSet: Unpackable where T: Unpackable {
	@inlinable
	public init(from unpacker: inout Pack.Unpacker) throws {
		self.value = try unpacker.unpack(T.self)
	}
}
#endif
