//
//  LY_List_Custom_Suggestions_Tip_View.swift
//  ListYa
//
//  Created by BLIN Michael on 16/05/2023.
//

import Foundation
import UIKit

public class LY_List_Custom_Suggestions_Tip_View : LY_Tip_View {
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		stackView.alignment = .center
		imageView.image = UIImage(named: "placeholder_suggestions")
		titleLabel.text = String(key: "lists.custom.tip.suggestions.title")
		contentLabel.text = String(key: "lists.custom.tip.suggestions.content")
		closeButton.isHidden = true
		
		let button:LY_Button = .init()
		button.image = UIImage(systemName: "chevron.right")
		button.isPrimary = false
		button.style = .transparent
		button.snp.removeConstraints()
		button.configuration?.contentInsets = .zero
		button.setContentHuggingPriority(.init(1000), for: .horizontal)
		button.setContentCompressionResistancePriority(.init(1000), for: .horizontal)
		stackView.addArrangedSubview(button)
	}
	
	required init(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
