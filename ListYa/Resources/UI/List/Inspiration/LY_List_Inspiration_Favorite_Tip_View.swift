//
//  LY_List_Inspiration_Favorite_Tip_View.swift
//  ListYa
//
//  Created by BLIN Michael on 16/05/2023.
//

import Foundation
import UIKit

public class LY_List_Inspiration_Favorite_Tip_View : LY_Tip_View {
	
	public override var userDefaultKey: UserDefaults.Keys? {
		
		return .listInspirationsFavorite
	}
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		imageView.image = UIImage(named: "placeholder_favorite")
		titleLabel.text = String(key: "lists.inspirations.tip.favorite.title")
		contentLabel.text = String(key: "lists.inspirations.tip.favorite.content")
	}
	
	required init(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
