//
//  LY_List_Custom_EmojiPicker.swift
//  ListYa
//
//  Created by BLIN Michael on 27/03/2023.
//

import Foundation
import UIKit
import ElegantEmojiPicker

public class LY_List_Custom_EmojiPicker : ElegantEmojiPicker {
	
	public var handler:((String?)->Void)?
	
	public override init(delegate: ElegantEmojiPickerDelegate? = nil, configuration: ElegantConfiguration = ElegantConfiguration(), localization: ElegantLocalization = ElegantLocalization(), sourceView: UIView? = nil, sourceNavigationBarButton: UIBarButtonItem? = nil) {
		
		var emojiCategoryTitles:[EmojiCategory:String] = .init()
		for i in 0..<EmojiCategory.allCases.count {
			emojiCategoryTitles[EmojiCategory.allCases[i]] = String(key: "list.alert.create.emoji.section.\(i)")
		}
		
		var localization:ElegantLocalization = .init()
		localization.searchFieldPlaceholder = String(key: "list.alert.create.emoji.search.placeholder")
		localization.searchResultsTitle = String(key: "list.alert.create.emoji.search.results")
		localization.searchResultsEmptyTitle = String(key: "list.alert.create.emoji.search.empty")
		localization.randomButtonTitle = String(key: "list.alert.create.emoji.random")
		localization.emojiCategoryTitles = emojiCategoryTitles
		
		super.init(delegate: delegate, configuration: configuration, localization: localization, sourceView: sourceView, sourceNavigationBarButton: sourceNavigationBarButton)
		
		self.delegate = self
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}

extension LY_List_Custom_EmojiPicker : ElegantEmojiPickerDelegate {
	
	public func emojiPicker(_ picker: ElegantEmojiPicker, didSelectEmoji emoji: Emoji?) {
		
		handler?(emoji?.emoji)
	}
}
