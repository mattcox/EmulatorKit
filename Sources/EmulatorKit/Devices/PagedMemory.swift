//
//  PagedMemory.swift
//  EmulatorKit
//
//  Created by Matt Cox on 07/12/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

/// RAM and ROM split into fixed-size pages, any of which can be mapped into
/// the slots of a CPU's 64 KiB address space.
///
/// This is how most 8-bit machines bank switch: the Spectrum 128K maps 16 KiB
/// pages into four slots, the Amstrad CPC and MSX do the same with their own
/// rules, and an 8 KiB page size suits others. The machine decides which
/// page goes where; this type only does the lookup, which is the hot path of
/// every memory access, so a read is one table lookup and one array index.
///
/// A slot can be mapped read-only (ROM): writes to it are discarded. A slot
/// can also be left unmapped: it reads as `0xFF`, what a data bus with
/// nothing driving it usually reads, and writes are discarded.
///
public struct PagedMemory: Sendable {
/// The size of each page in bytes, a power of two.
///
	public let pageSize: Int

/// The number of pages, not counting the two internal ones below.
///
	public let pageCount: Int

/// Every page, one after another, followed by two internal pages: one
/// of `0xFF` that unmapped slots read, and one that discarded writes go
/// to.
///
	@usableFromInline
	var storage: [UInt8]

/// For each slot, where reads from it come from in `storage`: the page
/// mapped there, or the page of `0xFF` if the slot is unmapped.
///
	@usableFromInline
	var readOffsets: [Int]

/// For each slot, where writes to it land in `storage`: the page mapped
/// there, or the discard page if the slot is read-only or unmapped.
///
	@usableFromInline
	var writeOffsets: [Int]

/// The page mapped into each slot, or `nil` when unmapped.
///
	public private(set) var mappedPages: [Int?]

/// How far to shift an address right to get its slot.
///
	@usableFromInline
	let slotShift: UInt16

/// The bits of an address that give the offset within a page.
///
	@usableFromInline
	let offsetMask: UInt16

/// Creates memory with every page cleared to zero and every slot unmapped.
///
/// - Parameters:
///   - pageSize: The size of a page, a power of two from 256 bytes to 64 KiB.
///   - pageCount: The number of pages, for RAM and ROM together.
///
	public init(pageSize: Int, pageCount: Int) {
		precondition(pageSize >= 256 && pageSize <= 65_536 && pageSize & (pageSize - 1) == 0, "The page size must be a power of two from 256 bytes to 64 KiB")
		precondition(pageCount > 0, "There must be at least one page")
		self.pageSize = pageSize
		self.pageCount = pageCount
		self.slotShift = UInt16(pageSize.trailingZeroBitCount)
		self.offsetMask = UInt16(truncatingIfNeeded: pageSize - 1)

		storage = Array(repeating: 0, count: (pageCount + 2) * pageSize)
		let unmapped = pageCount * pageSize
		for index in unmapped..<(unmapped + pageSize) {
			storage[index] = 0xFF
		}

		let slotCount = 65_536 / pageSize
		readOffsets = Array(repeating: unmapped, count: slotCount)
		writeOffsets = Array(repeating: unmapped + pageSize, count: slotCount)
		mappedPages = Array(repeating: nil, count: slotCount)
	}

/// The number of slots in the address space: 65,536 divided by the page size.
///
	public var slotCount: Int {
		readOffsets.count
	}

/// Maps `page` into `slot`. A read-only slot ignores writes, as ROM does.
///
/// - Parameters:
///   - page: The page to map.
///   - slot: The slot to map it into.
///   - readOnly: Whether writes to the slot are discarded.
///
	public mutating func map(page: Int, toSlot slot: Int, readOnly: Bool = false) {
		precondition((0..<pageCount).contains(page), "Page \(page) is out of range")
		let offset = page * pageSize
		readOffsets[slot] = offset
		writeOffsets[slot] = readOnly ? discardOffset : offset
		mappedPages[slot] = page
	}

/// Leaves `slot` with nothing in it: it reads as `0xFF` and ignores writes.
///
/// - Parameters:
///   - slot: The slot to empty.
///
	public mutating func unmap(slot: Int) {
		readOffsets[slot] = unmappedOffset
		writeOffsets[slot] = discardOffset
		mappedPages[slot] = nil
	}

	private var unmappedOffset: Int {
		pageCount * pageSize
	}

	private var discardOffset: Int {
		(pageCount + 1) * pageSize
	}

/// Reads a byte through the current mapping.
///
/// - Parameters:
///   - address: The CPU address.
///
/// - Returns: The byte.
///
	@inlinable
	@inline(__always)
	public func read(_ address: UInt16) -> UInt8 {
		read(address, slotShift: slotShift)
	}

/// Reads a byte through the current mapping, for a caller that knows the
/// page size when it is compiled. Passing it as a constant saves working
/// out the slot and offset from the stored page size, on the hot path.
///
/// - Parameters:
///   - address: The CPU address.
///   - slotShift: How far to shift an address right to get its slot: the
///     page size's power of two. Must match the page size the memory was
///     created with.
///
/// - Returns: The byte.
///
	@inlinable
	@inline(__always)
	public func read(_ address: UInt16, slotShift: UInt16) -> UInt8 {
		assert(slotShift == self.slotShift, "slotShift doesn't match the page size")
		let offsetMask: UInt16 = (1 << slotShift) &- 1

		// Unchecked (in release builds): the slot comes from the address's
		// top bits, so is always in range, and every slot's offset starts
		// a whole page in `storage`, which the rest of the address stays
		// within. On a microcontroller the checks cost more than the read.
		//
		return readOffsets.withUnsafeBufferPointer { offsets in
			storage.withUnsafeBufferPointer { bytes in
				bytes[offsets[Int(address &>> slotShift)] &+ Int(address & offsetMask)]
			}
		}
	}

/// Writes a byte through the current mapping. Writes to read-only and
/// unmapped slots are discarded.
///
/// - Parameters:
///   - address: The CPU address.
///   - value: The byte to write.
///
	@inlinable
	@inline(__always)
	public mutating func write(_ address: UInt16, _ value: UInt8) {
		write(address, value, slotShift: slotShift)
	}

/// Writes a byte through the current mapping, for a caller that knows the
/// page size when it is compiled, as ``read(_:slotShift:)`` reads.
///
/// - Parameters:
///   - address: The CPU address.
///   - value: The byte to write.
///   - slotShift: The page size's power of two. Must match the page size
///     the memory was created with.
///
	@inlinable
	@inline(__always)
	public mutating func write(_ address: UInt16, _ value: UInt8, slotShift: UInt16) {
		assert(slotShift == self.slotShift, "slotShift doesn't match the page size")
		let offsetMask: UInt16 = (1 << slotShift) &- 1

		// Unchecked, as in read(_:slotShift:).
		//
		let offset = writeOffsets.withUnsafeBufferPointer { offsets in
			offsets[Int(address &>> slotShift)] &+ Int(address & offsetMask)
		}
		storage.withUnsafeMutableBufferPointer { bytes in
			bytes[offset] = value
		}
	}

// For what the CPU doesn't see through the mapping: video hardware
// reading a page that isn't mapped, loading ROMs, and snapshots.
//

/// Reads a byte from a page, whether or not it is mapped.
///
/// - Parameters:
///   - page: The page.
///   - offset: The offset within the page.
///
/// - Returns: The byte.
///
	@inlinable
	public func read(page: Int, offset: Int) -> UInt8 {
		storage[page * pageSize + offset]
	}

/// Writes a byte to a page, whether or not it is mapped or read-only.
///
/// - Parameters:
///   - page: The page.
///   - offset: The offset within the page.
///   - value: The byte to write.
///
	public mutating func write(page: Int, offset: Int, _ value: UInt8) {
		storage[page * pageSize + offset] = value
	}

/// A page's bytes.
///
/// - Parameters:
///   - page: The page.
///
/// - Returns: The page's bytes.
///
	public func bytes(ofPage page: Int) -> ArraySlice<UInt8> {
		precondition((0..<pageCount).contains(page), "Page \(page) is out of range")
		let start = page * pageSize
		return storage[start..<(start + pageSize)]
	}

/// Calls `body` with a page's bytes, without copying them. For hardware
/// that reads a lot of a page at once, such as video.
///
/// - Parameters:
///   - page: The page.
///   - body: Called with the page's bytes, which are only valid during the call.
///
/// - Returns: What `body` returns.
///
	@inlinable
	public func withBytes<Result>(ofPage page: Int, _ body: (UnsafeBufferPointer<UInt8>) -> Result) -> Result {
		precondition((0..<pageCount).contains(page), "Page \(page) is out of range")
		// Wrapping arithmetic: the page is in range, so neither end can
		// overflow, and overflow checks are a library call on some cores.
		//
		return storage.withUnsafeBufferPointer { all in
			body(UnsafeBufferPointer(rebasing: all[(page &* pageSize)..<((page &+ 1) &* pageSize)]))
		}
	}

/// Replaces the start of a page with `bytes`, which must fit in it.
///
/// - Parameters:
///   - bytes: The bytes, no more than a page.
///   - page: The page.
///
	public mutating func load<Bytes: Collection>(_ bytes: Bytes, intoPage page: Int) where Bytes.Element == UInt8 {
		precondition((0..<pageCount).contains(page), "Page \(page) is out of range")
		precondition(bytes.count <= pageSize, "\(bytes.count) bytes don't fit in a page of \(pageSize)")
		var index = page * pageSize
		for byte in bytes {
			storage[index] = byte
			index += 1
		}
	}

/// Copies `count` bytes of a page, starting at `offset`, into the start
/// of `buffer`, which must be at least that big.
///
/// - Parameters:
///   - page: The page.
///   - offset: Where in the page to start.
///   - count: The number of bytes.
///   - buffer: Where the bytes go, from its start.
///
	public func copy(page: Int, offset: Int, count: Int, into buffer: inout [UInt8]) {
		let start = page * pageSize + offset
		precondition(offset >= 0 && offset + count <= pageSize && count <= buffer.count, "The copy doesn't fit")
		for index in 0..<count {
			buffer[index] = storage[start + index]
		}
	}

/// Clears pages to zero, such as the RAM at power-on.
///
/// - Parameters:
///   - pages: The pages to clear.
///
	public mutating func clear(pages: Range<Int>) {
		precondition(pages.lowerBound >= 0 && pages.upperBound <= pageCount, "Pages \(pages) are out of range")
		for index in (pages.lowerBound * pageSize)..<(pages.upperBound * pageSize) {
			storage[index] = 0
		}
	}
}
