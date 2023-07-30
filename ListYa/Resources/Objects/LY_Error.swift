//
//  LY_Error.swift
//  ListYa
//
//  Created by BLIN Michael on 18/03/2023.
//

import Foundation

public class LY_Error : NSError {
	
	public convenience init(_ string:String?) {
		
		self.init(domain: Bundle.main.bundleIdentifier ?? "", code: 000, userInfo: [NSLocalizedDescriptionKey: String(key: string ?? "")])
	}
}
