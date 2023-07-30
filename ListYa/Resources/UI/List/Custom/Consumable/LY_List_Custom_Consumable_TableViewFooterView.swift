//
//  LY_List_Custom_Consumable_TableViewFooterView.swift
//  ListYa
//
//  Created by BLIN Michael on 22/03/2023.
//

import Foundation
import UIKit

public class LY_List_Custom_Consumable_TableViewFooterView : UITableViewHeaderFooterView {
	
	public class var identifier: String {
		
		return "consumableTableViewFooteriew"
	}
	public var handler:(()->Void)?
	
	public override init(reuseIdentifier: String?) {
		
		super.init(reuseIdentifier: reuseIdentifier)
		
		let button:LY_Button = .init(String(key: "consumable.create.button")) { [weak self] _ in
			
			self?.handler?()
		}
		button.image = UIImage(systemName: "plus.circle")
		button.style = .tinted
		contentView.addSubview(button)
		button.snp.makeConstraints { make in
			make.edges.equalToSuperview().inset(UI.Margins)
		}
	}
	
	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
}
