//
//  UIApplicationShortcutItem_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 15/03/2023.
//

import Foundation
import UIKit

extension UIApplicationShortcutItem {
	
	private enum Category : String, CaseIterable {
		
		case Lists = "Lists"
		case Inspirations = "Inspirations"
		case Account = "Account"
	}
	
	public static var all:[UIApplicationShortcutItem] {
		
		let listsShortcut = UIApplicationShortcutItem(type: Category.Lists.rawValue, localizedTitle: String(key: "shortcuts.lists"), localizedSubtitle: nil, icon: UIApplicationShortcutIcon(systemImageName: "list.bullet"), userInfo: nil)
		let inspirationsShortcut = UIApplicationShortcutItem(type: Category.Inspirations.rawValue, localizedTitle: String(key: "shortcuts.inspirations"), localizedSubtitle: nil, icon: UIApplicationShortcutIcon(systemImageName: "lightbulb.2"), userInfo: nil)
		let accountShortcut = UIApplicationShortcutItem(type: Category.Account.rawValue, localizedTitle: String(key: "shortcuts.account"), localizedSubtitle: nil, icon: UIApplicationShortcutIcon(systemImageName: "person"), userInfo: nil)
		return [listsShortcut,inspirationsShortcut,accountShortcut]
	}
	
	public func handle() {
		
		if let tabBarIndex = [
			
			(LY_TabBarController.Indexes.Lists,UIApplicationShortcutItem.Category.Lists),
			(LY_TabBarController.Indexes.Inspirations,UIApplicationShortcutItem.Category.Inspirations),
			(LY_TabBarController.Indexes.Account,UIApplicationShortcutItem.Category.Account)
			
		].first(where: { $0.1.rawValue == type }) {
			
			LY_TabBarController.select(tabBarIndex.0)
		}
	}
}
