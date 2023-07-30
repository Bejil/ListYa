//
//  UIColor_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 27/03/2023.
//

import Foundation
import UIKit

extension UIColor {
	
	public static var random: UIColor {
		
		let hue : CGFloat = CGFloat(arc4random() % 256) / 256
		let saturation : CGFloat = CGFloat(arc4random() % 128) / 256 + 0.5
		let brightness : CGFloat = CGFloat(arc4random() % 128) / 256 + 0.5
		
		return UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: 1)
	}
	
	public var hexString:String? {
		
		guard let components = cgColor.components, components.count >= 3 else {
			
			return nil
		}
		
		let r = Float(components[0])
		let g = Float(components[1])
		let b = Float(components[2])
		
		return String(format: "%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255))
	}
}
