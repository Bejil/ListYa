//
//  Numeric_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 31/03/2023.
//

import Foundation

extension Numeric {
	
	public var formatted:String? {
		
		let formatter = NumberFormatter()
		formatter.numberStyle = .decimal
		formatter.groupingSeparator = " "
		
		return formatter.string(for: self)
	}
}
