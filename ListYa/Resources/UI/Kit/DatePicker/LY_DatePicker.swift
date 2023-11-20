//
//  LY_DatePicker.swift
//  ListYa
//
//  Created by BLIN Michael on 06/11/2023.
//

import Foundation
import UIKit

public class LY_DatePicker : UIDatePicker {
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		tintColor = Colors.Secondary
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
