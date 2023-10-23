//
//  LY_List_TableViewCell.swift
//  ListYa
//
//  Created by BLIN Michael on 20/03/2023.
//

import Foundation
import UIKit

public class LY_List_TableViewCell : LY_TableViewCell {
	
	public override class var identifier: String {
		
		return "listTableViewCellIdentifier"
	}
	
	public var list:LY_List? {
		
		didSet {
			
			emojiView.backgroundColor = list?.color?.color.withAlphaComponent(0.25)
			
			emojiImageView.url = list?.pictureUrl
			emojiImageView.isHidden = emojiImageView.url?.isEmpty ?? true
			
			emojiLabel.text = list?.emoji
			emojiLabel.isHidden = !emojiImageView.isHidden
			
			titleLabel.text = list?.name
			creationDateLabel.text = list?.readableCreationDate
		}
	}
	public lazy var contentStackView:UIStackView = {
		
		$0.axis = .horizontal
		$0.spacing = UI.Margins
		$0.alignment = .center
		return $0
		
	}(UIStackView(arrangedSubviews: [emojiView,detailsStackView]))
	public lazy var emojiView:UIView = {
		
		$0.snp.makeConstraints { make in
			make.size.equalTo(4*UI.Margins)
		}
		$0.layer.cornerRadius = (4*UI.Margins)/2.5
		$0.layer.masksToBounds = true
		$0.addSubview(emojiImageView)
		emojiImageView.snp.makeConstraints { make in
			make.edges.equalToSuperview()
		}
		$0.addSubview(emojiLabel)
		emojiLabel.snp.makeConstraints { make in
			make.edges.equalToSuperview().inset(UI.Margins/2)
		}
		return $0
		
	}(UIView())
	public lazy var emojiLabel:LY_Label = {
		
		$0.textAlignment = .center
		$0.font = Fonts.Content.Title.H1
		$0.adjustsFontSizeToFitWidth = true
		$0.minimumScaleFactor = 0.5
		return $0
		
	}(LY_Label())
	public lazy var emojiImageView:LY_ImageView = {
		
		$0.contentMode = .scaleAspectFill
		return $0
		
	}(LY_ImageView())
	public lazy var detailsStackView:UIStackView = {
		
		$0.axis = .vertical
		$0.setCustomSpacing(UI.Margins/2, after: creationDateLabel)
		return $0
		
	}(UIStackView(arrangedSubviews: [titleLabel,creationDateLabel]))
	public lazy var titleLabel:LY_Label = {
		
		$0.font = Fonts.Content.Title.H3
		return $0
		
	}(LY_Label())
	public lazy var creationDateLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Regular.withSize(Fonts.Size-4)
		$0.textColor = Colors.Content.Text.withAlphaComponent(0.5)
		return $0
		
	}(LY_Label())
	
	public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
		
		super.init(style: style, reuseIdentifier: reuseIdentifier)
		
		accessoryType = .disclosureIndicator
		
		contentView.addSubview(contentStackView)
		contentStackView.snp.makeConstraints { make in
			make.edges.equalToSuperview().inset(UI.Margins)
		}
	}
	
	required init?(coder aDecoder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
