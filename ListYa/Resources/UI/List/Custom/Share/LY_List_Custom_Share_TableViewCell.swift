//
//  LY_List_Custom_Share_TableViewCell.swift
//  ListYa
//
//  Created by BLIN Michael on 22/05/2023.
//

import Foundation
import UIKit
import Alamofire
import AlamofireImage

public class LY_List_Custom_Share_TableViewCell : LY_TableViewCell {
	
	public override class var identifier: String {
		
		return "listCustomShareTableViewCellIdentifier"
	}
	public var user:LY_User? {
		
		didSet {
			
			profileImageview.image = UIImage(named: "placeholder_profile")
			
			if let pictureUrl = user?.pictureUrl {
				
				profileImageview.showLoadingIndicatorView()
				
				AF.request(pictureUrl).responseImage { [weak self] response in
					
					self?.profileImageview.dismissLoadingIndicatorView()
					
					if let image = response.value {
						
						self?.profileImageview.image = image
					}
				}
			}
			
			displayNameLabel.text = user?.displayName
		}
	}
	public var isSynch:Bool? {
		
		didSet {
			
			isSynchLabel.text = isSynch ?? false ? String(key: "Synchronisé") : nil
		}
	}
	private lazy var profileImageview:UIImageView = {
		
		$0.contentMode = .scaleAspectFill
		$0.clipsToBounds = true
		$0.snp.makeConstraints { make in
			make.size.equalTo(2*UI.Margins)
		}
		$0.layer.cornerRadius = (2*UI.Margins)/2.5
		$0.layer.masksToBounds = true
		return $0
		
	}(UIImageView())
	private lazy var displayNameLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Bold
		return $0
		
	}(LY_Label())
	private lazy var isSynchLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Regular.withSize(Fonts.Size-2)
		$0.textColor = .lightGray
		return $0
		
	}(LY_Label())
	
	public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
		
		super.init(style: style, reuseIdentifier: reuseIdentifier)
		
		let contentStackView:UIStackView = .init(arrangedSubviews: [displayNameLabel,isSynchLabel])
		contentStackView.axis = .vertical
		
		let stackView:UIStackView = .init(arrangedSubviews: [profileImageview,contentStackView])
		stackView.axis = .horizontal
		stackView.spacing = UI.Margins
		stackView.alignment = .center
		contentView.addSubview(stackView)
		stackView.snp.makeConstraints { make in
			make.edges.equalToSuperview().inset(UI.Margins)
		}
		
		
	}
	
	required init?(coder aDecoder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
