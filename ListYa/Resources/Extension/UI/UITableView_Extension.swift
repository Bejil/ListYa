//
//  UITableView_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 31/03/2023.
//

import Foundation
import UIKit

extension UITableView {
	
	public var allIndexPaths:[IndexPath] {
		
		var indexPaths:[IndexPath] = .init()
		
		for section in 0..<numberOfSections {
			for row in 0..<numberOfRows(inSection: section) {
				
				indexPaths.append(.init(row: row, section: section))
			}
		}
		
		return indexPaths
	}
}
