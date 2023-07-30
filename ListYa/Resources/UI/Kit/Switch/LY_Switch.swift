//
//  LY_Switch.swift
//  ListYa
//
//  Created by BLIN Michael on 21/05/2023.
//

import Foundation
import UIKit

public class LY_Switch : UISwitch {
	
	public override init(frame: CGRect) {
		
		super.init(frame: .zero)
		
		onTintColor = Colors.Primary
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
