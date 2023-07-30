//
//  LY_SegmentedControl.swift
//  ListYa
//
//  Created by BLIN Michael on 22/03/2023.
//

import Foundation
import UIKit

public class LY_SegmentedControl: UISegmentedControl {
	
	convenience init() {
		
		self.init(items: [])
	}
	
	public override init(items: [Any]?) {
		
		super.init(items: items)
		
		setUp()
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	private func setUp() {
		
		apportionsSegmentWidthsByContent = true
		selectedSegmentTintColor = Colors.Button.Primary.Background
		backgroundColor = Colors.Button.Primary.Background.withAlphaComponent(0.1)
		setTitleTextAttributes([.foregroundColor: Colors.Button.Primary.Background, .font: Fonts.Content.Text.Regular.withSize(Fonts.Size-3) as Any], for:.normal)
		setTitleTextAttributes([.foregroundColor: Colors.Button.Primary.Content, .font: Fonts.Content.Text.Bold.withSize(Fonts.Size-3) as Any], for:.selected)
		snp.makeConstraints { make in
			make.height.equalTo(3 * UI.Margins)
		}
	}
}
