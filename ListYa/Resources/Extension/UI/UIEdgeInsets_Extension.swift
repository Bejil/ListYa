//
//  UIEdgeInsets_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 20/03/2023.
//

import Foundation
import UIKit

extension UIEdgeInsets {
	
	init(_ all:CGFloat) {
		
		self.init(top: all, left: all, bottom: all, right: all)
	}
	
	init(horizontal:CGFloat) {
		
		self.init(top: 0, left: horizontal, bottom: 0, right: horizontal)
	}
	
	init(vertical:CGFloat) {
		
		self.init(top: vertical, left: 0, bottom: vertical, right: 0)
	}
	
	init(horizontal:CGFloat, vertical:CGFloat) {
		
		self.init(top: vertical, left: horizontal, bottom: vertical, right: horizontal)
	}
}

extension NSDirectionalEdgeInsets {
	
	init(_ all:CGFloat) {
		
		self.init(top: all, leading: all, bottom: all, trailing: all)
	}
	
	init(horizontal:CGFloat) {
		
		self.init(top: 0, leading: horizontal, bottom: 0, trailing: horizontal)
	}
	
	init(vertical:CGFloat) {
		
		self.init(top: vertical, leading: 0, bottom: vertical, trailing: 0)
	}
	
	init(horizontal:CGFloat, vertical:CGFloat) {
		
		self.init(top: vertical, leading: horizontal, bottom: vertical, trailing: horizontal)
	}
}
