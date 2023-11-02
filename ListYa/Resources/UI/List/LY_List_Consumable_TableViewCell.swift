//
//  LY_List_Consumable_TableViewCell.swift
//  ListYa
//
//  Created by BLIN Michael on 21/03/2023.
//

import Foundation
import UIKit

public class LY_List_Consumable_TableViewCell : LY_TableViewCell {
	
	public override class var identifier: String {
		
		return "listConsumableTableViewCellIdentifier"
	}
	public var consumable:LY_List.Consumable? {
		
		didSet {
			
			titleLabel.text = consumable?.name
			quantityLabel.text = consumable?.readableQuantity
		}
	}
	public lazy var containerStackView:UIStackView = {
		
		$0.axis = .horizontal
		$0.spacing = UI.Margins
		$0.alignment = .center
		
		let stackView:UIStackView = .init(arrangedSubviews: [titleLabel,subtitleLabel])
		stackView.axis = .vertical
		$0.addArrangedSubview(stackView)
		$0.addArrangedSubview(quantityLabel)
		
		return $0
		
	}(UIStackView())
	public lazy var titleLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Bold
		$0.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
		return $0
		
	}(LY_Label())
	public lazy var subtitleLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Regular.withSize(Fonts.Size-4)
		$0.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
		return $0
		
	}(LY_Label())
	public lazy var quantityLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Regular
		$0.textAlignment = .right
		return $0
		
	}(LY_Label())
	
	public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
		
		super.init(style: style, reuseIdentifier: reuseIdentifier)
		
		contentView.addSubview(containerStackView)
		containerStackView.snp.makeConstraints { make in
			make.edges.equalToSuperview().inset(UI.Margins)
		}
	}
	
	required init?(coder aDecoder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
