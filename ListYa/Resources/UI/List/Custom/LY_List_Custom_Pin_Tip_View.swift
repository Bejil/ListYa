//
//  LY_List_Custom_Pin_Tip_View.swift
//  ListYa
//
//  Created by BLIN Michael on 16/05/2023.
//

import Foundation
import UIKit

public class LY_List_Custom_Pin_Tip_View : LY_Tip_View {
	
	public override var userDefaultKey: UserDefaults.Keys? {
		
		return .listCustomPin
	}
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		imageView.image = UIImage(named: "placeholder_pin")
		titleLabel.text = String(key: "lists.custom.tip.pin.title")
		contentLabel.text = String(key: "lists.custom.tip.pin.content")
	}
	
	required init(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
