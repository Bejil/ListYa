//
//  LY_Stepper.swift
//  ListYa
//
//  Created by BLIN Michael on 20/11/2023.
//

import Foundation
import UIKit

public class LY_Stepper : UIStepper {
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		tintColor = Colors.Primary
		setDecrementImage(UIImage(systemName: "minus.circle.fill"), for: .normal)
		setDecrementImage(UIImage(systemName: "minus.circle")?.withTintColor(Colors.Content.Text.withAlphaComponent(0.5), renderingMode: .alwaysOriginal), for: .disabled)
		setIncrementImage(UIImage(systemName: "plus.circle.fill"), for: .normal)
		setIncrementImage(UIImage(systemName: "plus.circle")?.withTintColor(Colors.Content.Text.withAlphaComponent(0.5), renderingMode: .alwaysOriginal), for: .disabled)
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
