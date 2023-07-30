//
//  UIImage_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 21/05/2023.
//

import Foundation
import UIKit

extension UIImage {
	
	public func png() -> Data? {
		
		return flattened().pngData()
	}
	
	private func flattened() -> UIImage {
		
		if imageOrientation == .up { return self }
		let format = imageRendererFormat
		return UIGraphicsImageRenderer(size: size, format: format).image { _ in draw(at: .zero) }
	}
	
	func scalePreservingAspectRatio(targetSize: CGSize) -> UIImage {
			// Determine the scale factor that preserves aspect ratio
		let widthRatio = targetSize.width / size.width
		let heightRatio = targetSize.height / size.height
		
		let scaleFactor = min(widthRatio, heightRatio)
		
			// Compute the new image size that preserves aspect ratio
		let scaledImageSize = CGSize(
			width: size.width * scaleFactor,
			height: size.height * scaleFactor
		)
		
			// Draw and return the resized UIImage
		let renderer = UIGraphicsImageRenderer(
			size: scaledImageSize
		)
		
		let scaledImage = renderer.image { _ in
			self.draw(in: CGRect(
				origin: .zero,
				size: scaledImageSize
			))
		}
		
		return scaledImage
	}
}

