//
//  IndexedFrame.swift
//  EmulatorKit
//
//  Created by Matt Cox on 07/12/2026.
//  Copyright © 2026 Matt Cox. All rights reserved.
//

/// A frame whose pixels are palette indices, one byte each.
///
/// Machines with a fixed palette draw these: a byte a pixel is a quarter of
/// the memory of 32-bit colour, and the display hardware, or the host, maps
/// the indices to real colours at the very end.
///
public typealias IndexedFrame = FrameBuffer<UInt8>

extension FrameBuffer where Pixel == UInt8 {
/// A frame of `width` × `height` pixels, all `index`.
///
/// - Parameters:
///   - width: The width in pixels.
///   - height: The height in pixels.
///   - index: The palette index every pixel starts as.
///
	public init(width: Int, height: Int, filledWith index: UInt8 = 0) {
		self.init(
			width: width,
			height: height,
			pixels: Array(repeating: index, count: width * height),
			timestampCycles: 0
		)
	}

/// The frame in real colours: each pixel is `palette[index]`. Every index
/// in the frame must be in the palette.
///
/// Inlinable so it is specialised for the caller's colour type: generic
/// code across modules otherwise boxes every pixel.
///
/// - Parameters:
///   - palette: The colour for each index.
///
/// - Returns: The frame in colours.
///
	@inlinable
	public func converted<Color: Sendable>(using palette: [Color]) -> FrameBuffer<Color> {
		precondition(palette.count >= 256 || pixels.allSatisfy { Int($0) < palette.count }, "A pixel is outside the palette")
		let count = pixels.count
		let colors = [Color](unsafeUninitializedCapacity: count) { output, initializedCount in
			pixels.withUnsafeBufferPointer { indices in
				palette.withUnsafeBufferPointer { palette in
					for index in 0..<count {
						(output.baseAddress! + index).initialize(to: palette[Int(indices[index])])
					}
				}
			}
			initializedCount = count
		}
		return FrameBuffer<Color>(width: width, height: height, pixels: colors, timestampCycles: timestampCycles)
	}
}
