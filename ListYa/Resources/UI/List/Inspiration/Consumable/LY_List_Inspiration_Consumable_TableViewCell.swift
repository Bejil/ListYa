//
//  LY_List_Inspiration_Consumable_TableViewCell.swift
//  ListYa
//
//  Created by BLIN Michael on 02/11/2023.
//

import Foundation
import UIKit

public class LY_List_Inspiration_Consumable_TableViewCell : LY_List_Suggestions_Consumable_TableViewCell {
	
	private lazy var editButton:LY_Button = {
		
		$0.style = .transparent
		$0.image = UIImage(systemName: "slider.vertical.3")
		$0.configuration?.baseForegroundColor =  Colors.Content.Text.withAlphaComponent(0.5)
		$0.showsMenuAsPrimaryAction = true
		$0.menu = menu
		$0.configuration?.contentInsets = .zero
		$0.snp.makeConstraints { make in
			make.size.equalTo(2*UI.Margins)
		}
		return $0
		
	}(LY_Button())
	
	public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
		
		super.init(style: style, reuseIdentifier: reuseIdentifier)
		
		containerStackView.addArrangedSubview(editButton)
	}
	
	required init?(coder aDecoder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		UIView.animate {
			
			self.copyButton.isHidden = editing
			self.copyButton.alpha = self.copyButton.isHidden ? 0.0 : 1.0
			self.copyButton.superview?.layoutIfNeeded()
			
			self.editButton.isHidden = !editing
			self.editButton.alpha = self.editButton.isHidden ? 0.0 : 1.0
			self.editButton.superview?.layoutIfNeeded()
		}
	}
}
