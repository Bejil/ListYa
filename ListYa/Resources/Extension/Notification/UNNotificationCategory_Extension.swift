//
//  UNNotificationCategory_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 07/06/2021.
//

import Foundation
import UserNotifications

extension UNNotificationCategory {
	
	public enum Category : String, CaseIterable {

		case Lists = "lists"
		case Menu = "menu"
		case Inspirations = "inspirations"
		case Account = "account"
		case Share = "share"
	}
	
	public static func category(_ category:Category) -> UNNotificationCategory {
		
		UNNotificationCategory(identifier: category.rawValue, actions: UNNotificationAction.all, intentIdentifiers: [], options: .customDismissAction)
	}
	
	public static var all:Set<UNNotificationCategory> = Set(Category.allCases.compactMap({ category($0) }))
}
