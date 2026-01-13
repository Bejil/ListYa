//
//  LY_List_Suggestions_Tip_View.swift
//  ListYa
//
//  Created by BLIN Michael on 16/05/2023.
//

import Foundation
import UIKit

public class LY_List_Suggestions_Tip_View : LY_Tip_View {
	
	public override var userDefaultKey: UserDefaults.Keys? {
		
		return .listSuggestions
	}
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		stackView.alignment = .center
		imageView.image = UIImage(named: "placeholder_suggestions")
		titleLabel.text = String(key: "lists.suggestions.tip.title")
		contentLabel.text = String(key: "lists.suggestions.tip.content")
	}
	
	required init(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
