//
//  LY_Share_Tip_View.swift
//  ListYa
//
//  Created by BLIN Michael on 16/05/2023.
//

import Foundation
import UIKit

public class LY_Share_Tip_View : LY_Tip_View {
	
	public override var userDefaultKey: UserDefaults.Keys? {
		
		return .shareApp
	}
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		closeButton.isHidden = true
		
		imageView.image = UIImage(named: "placeholder_share")
		contentStackView.insertArrangedSubview(imageView, at: 0)
		contentStackView.setCustomSpacing(UI.Margins, after: imageView)
		
		titleLabel.text = String(key: "share.tip.title")
		titleLabel.textAlignment = .center
		
		contentLabel.text = String(key: "share.tip.content")
		contentLabel.textAlignment = .center
		
		let button:LY_Button = .init(String(key: "share.tip.button")) { button in
			
			if let url = URL(string: "https://apps.apple.com/fr/app/id6447700278") {
				
				UI.MainController.present(UIActivityViewController(activityItems: [url], applicationActivities: nil), animated: true, completion: nil)
			}
		}
		contentStackView.addArrangedSubview(button)
		contentStackView.setCustomSpacing(UI.Margins, after: contentLabel)
		
		stackView.snp.remakeConstraints { make in
			make.edges.equalToSuperview()
		}
	}
	
	required init(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
