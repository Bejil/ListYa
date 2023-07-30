//
//  LY_CollectionView.swift
//  ListYa
//
//  Created by BLIN Michael on 21/03/2023.
//

import Foundation
import UIKit

public class LY_CollectionViewCell: UICollectionViewCell {
	
	public class var identifier: String {
		
		return "collectionViewCellIdentifier"
	}
	
	public override var isHighlighted: Bool {
		
		didSet {
			
			UIView.animate(withDuration: 0.3, delay: 0.0, options: [.curveEaseInOut,.allowUserInteraction], animations: {
				
				self.transform = self.isHighlighted ? .init(scaleX: 0.95, y: 0.95) : .identity
				
			}, completion: nil)
		}
	}
}
