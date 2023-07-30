//
//  LY_InAppPurchase_Tip_View.swift
//  ListYa
//
//  Created by BLIN Michael on 16/05/2023.
//

import Foundation
import UIKit

public class LY_InAppPurchase_Tip_View : LY_Tip_View {
	
	public override var userDefaultKey: UserDefaults.Keys? {
		
		return .inAppRemoveAds
	}
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		closeButton.isHidden = true
		
		imageView.image = UIImage(named: "placeholder_inapp")
		contentStackView.insertArrangedSubview(imageView, at: 0)
		contentStackView.setCustomSpacing(UI.Margins, after: imageView)
		
		titleLabel.text = String(key: "inApp.removeAds.tip.title")
		titleLabel.textAlignment = .center
		
		contentLabel.text = String(key: "inApp.removeAds.tip.content")
		contentLabel.textAlignment = .center
		
		let button:LY_Button = .init(String(key: "inApp.removeAds.tip.button")) { button in
			
			button?.isLoading = true
			
			LY_InAppPurchase.shared.removeAds {
				
				button?.isLoading = false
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
