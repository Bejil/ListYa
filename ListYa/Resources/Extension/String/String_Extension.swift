//
//  String_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 18/03/2023.
//

import Foundation
import UIKit
import CryptoKit

extension String {
	
	init(key:String) {
		
		self = NSLocalizedString(key, comment:"localizable string")
	}
	
	static public var randomEmoji:String? {
		
		return [
			0x1F600...0x1F636,
			0x1F645...0x1F64F,
			0x1F910...0x1F91F,
			0x1F30D...0x1F52D
		].randomElement()?.compactMap({ UnicodeScalar($0) }).map({ String($0) }).randomElement()
	}
	
	public var color:UIColor {
		
		let hex = trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
		
		guard let int = Scanner(string: hex).scanInt32(representation: .hexadecimal) else { return Colors.Primary }
		
		let a, r, g, b: Int32
		switch hex.count {
		case 3:     (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)  // RGB (12-bit)
		case 6:     (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)                    // RGB (24-bit)
		case 8:     (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)       // ARGB (32-bit)
		default:    (a, r, g, b) = (255, 0, 0, 0)
		}
		
		return UIColor(red: CGFloat(r) / 255.0, green: CGFloat(g) / 255.0, blue: CGFloat(b) / 255.0, alpha: CGFloat(a) / 255.0)
	}
	
	static var randomPassword:String {
		
		return String((0..<Int.random(in: 8...40)).compactMap{ _ in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!&^%$#@()/".randomElement() })
	}
	
	static var randomNonce:String {
		
		let charset: Array<Character> =
		Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
		var result = ""
		var remainingLength = 32
		
		while remainingLength > 0 {
			let randoms: [UInt8] = (0 ..< 16).map { _ in
				var random: UInt8 = 0
				let errorCode = SecRandomCopyBytes(kSecRandomDefault, 1, &random)
				if errorCode != errSecSuccess {
					fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)")
				}
				return random
			}
			
			randoms.forEach { random in
				if remainingLength == 0 {
					return
				}
				
				if random < charset.count {
					result.append(charset[Int(random)])
					remainingLength -= 1
				}
			}
		}
		
		return result
	}
	
	var sha256:String {
		
		let inputData = Data(self.utf8)
		let hashedData = SHA256.hash(data: inputData)
		let hashString = hashedData.compactMap {
			return String(format: "%02x", $0)
		}.joined()
		
		return hashString
	}
	
	var isValidDisplayName:Bool {
		
		return count >= 5
	}
	
	var rtfAttributedString:NSAttributedString? {
		
		let data = Data(self.utf8)
		
		do {
			
			return try NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.rtf], documentAttributes: nil)
		}
		catch {
			
			return NSAttributedString(string: self)
		}
	}
}
