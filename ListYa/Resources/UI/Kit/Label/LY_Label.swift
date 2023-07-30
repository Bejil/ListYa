//
//  LY_Label.swift
//  ListYa
//
//  Created by BLIN Michael on 19/03/2023.
//

import Foundation
import UIKit

public class LY_Label : UILabel {
	
	public var contentInsets:UIEdgeInsets = .zero {
		
		didSet {
			
			layoutIfNeeded()
		}
	}
	public override var intrinsicContentSize: CGSize {
		
		get {
			
			var size: CGSize = super.intrinsicContentSize
			size.width += contentInsets.left + contentInsets.right
			size.height += contentInsets.top + contentInsets.bottom
			return size
		}
	}
	
	convenience init(_ string:String?) {
		
		self.init(frame: .zero)
		
		text = string
	}
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		layer.masksToBounds = true
		numberOfLines = 0
		font = Fonts.Content.Text.Regular
		textColor = Colors.Content.Text
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func textRect(forBounds bounds: CGRect, limitedToNumberOfLines numberOfLines: Int) -> CGRect {
		
		let insetRect = bounds.inset(by: contentInsets)
		let textRect = super.textRect(forBounds: insetRect, limitedToNumberOfLines: numberOfLines)
		let invertedInsets = UIEdgeInsets(top: -contentInsets.top, left: -contentInsets.left, bottom: -contentInsets.bottom, right: -contentInsets.right)
		return textRect.inset(by: invertedInsets)
	}
	
	public override func drawText(in rect: CGRect) {
		
		super.drawText(in: rect.inset(by: contentInsets))
	}
	
	public func set(font:UIFont? = nil, color:UIColor? = nil, string:String) {
		
		if let text = text {
			
			var attributes:[NSAttributedString.Key : Any] = .init()
			
			if let font = font {
				
				attributes[.font] = font
			}
			
			if let color = color {
				
				attributes[.foregroundColor] = color
			}
			
			let attributedString:NSMutableAttributedString = .init(attributedString: attributedText ?? .init(string: text))
			
			if let range = text.range(of: string) {
				
				attributedString.addAttributes(attributes, range: NSRange(range, in: text))
				attributedText = attributedString
			}
		}
	}
	
	public func strikeThrough(_ isStrikeThrough: Bool = true) {
		
		guard let text = self.text else {
			
			return
		}
		
		if isStrikeThrough {
			
			let attributeString =  NSMutableAttributedString(string: text)
			attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: NSUnderlineStyle.single.rawValue, range: NSMakeRange(0,attributeString.length))
			attributeString.addAttribute(NSAttributedString.Key.strikethroughColor, value: Colors.Secondary, range: NSMakeRange(0,attributeString.length))
			self.attributedText = attributeString
			
		}
		else {
			
			let attributeString =  NSMutableAttributedString(string: text)
			attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: [] as NSArray, range: NSMakeRange(0,attributeString.length))
			self.attributedText = attributeString
		}
	}
}
