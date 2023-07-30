//
//  LY_TableViewHeaderView.swift
//  ListYa
//
//  Created by BLIN Michael on 22/03/2023.
//

import Foundation
import UIKit

public class LY_TableViewHeaderView : UITableViewHeaderFooterView {
	
	public class var identifier: String {
		
		return "tableViewHeaderView"
	}
	public lazy var label:LY_Label = {
		
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-1)
		$0.textColor = Colors.Content.Text.withAlphaComponent(0.5)
		$0.backgroundColor = Colors.Background.View
		return $0
		
	}(LY_Label())
	
	public override init(reuseIdentifier: String?) {
		
		super.init(reuseIdentifier: reuseIdentifier)
		
		backgroundView = .init()
		backgroundView?.backgroundColor = Colors.Background.View
		
		contentView.addSubview(label)
		label.snp.makeConstraints { make in
			make.left.top.right.equalToSuperview().inset(UI.Margins)
			make.bottom.equalToSuperview().inset(UI.Margins/2)
		}
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
