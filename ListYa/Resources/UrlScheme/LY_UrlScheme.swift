//
//  LY_UrlScheme.swift
//  ListYa
//
//  Created by BLIN Michael on 03/04/2023.
//

import Foundation
import UserNotifications
import UIKit
import FirebaseFirestore

public class LY_UrlScheme : Codable {
	
	static public func manage(category:String?, action:String? = nil, userInfo:[AnyHashable : Any]?) {
		
		if action != UNNotificationAction.Identifiers.Dismiss.rawValue {
			
			if category == UNNotificationCategory.Category.Share.rawValue, let id = userInfo?["id"] as? String, let isSynch = (userInfo?["isSynch"] as? NSString)?.boolValue {
				
				UIApplication.wait(0.5) {
					
					let alertController = LY_Alert_Controller.presentLoading()
					
					LY_List.get(id) { sourceList, error in
						
						alertController.close {
							
							if let error = error {
								
								LY_Alert_Controller.present(error)
							}
							else if let sourceList = sourceList,
									let sourceUid = sourceList.uid,
									let destinationUid = LY_Account.shared.user?.uid,
									sourceList.uid != destinationUid,
									!(sourceList.shares?.compactMap({ $0.uid }).contains(destinationUid) ?? false) {
								
								let destinationList:LY_List = .init()
								destinationList.emoji = sourceList.emoji
								destinationList.name = sourceList.name
								destinationList.color = sourceList.color
								destinationList.description = sourceList.description
								destinationList.consumables = sourceList.consumables
								destinationList.isOwner = false
								destinationList.shares = destinationList.shares ?? .init()
								destinationList.sharedUids = destinationList.sharedUids ?? .init()
								
								let sourceShare:LY_List.Share = .init()
								sourceShare.uid = sourceList.uid
								sourceShare.id = sourceList.id
								sourceShare.isSynch = isSynch
								destinationList.shares?.append(sourceShare)
								
								destinationList.sharedUids?.append(sourceUid)
								
								let alertController = LY_Alert_Controller.presentLoading()
								
								destinationList.saveCustom { error in
									
									alertController.close() {
										
										if let error = error {
											
											LY_Alert_Controller.present(error)
										}
										else {
											
											let destinationShare:LY_List.Share = .init()
											destinationShare.uid = destinationUid
											destinationShare.id = destinationList.id
											destinationShare.isSynch = isSynch
											
											sourceList.shares = sourceList.shares ?? .init()
											sourceList.shares?.append(destinationShare)
											
											sourceList.sharedUids = sourceList.sharedUids ?? .init()
											sourceList.sharedUids?.append(destinationUid)
											
											let alertController = LY_Alert_Controller.presentLoading()
											
											sourceList.updateCustom(except: destinationList.id) { error in
												
												alertController.close() {
													
													if let error = error {
														
														LY_Alert_Controller.present(error)
													}
													else {
														
														NotificationCenter.post(.updateLists)
														
														let alertController:LY_Alert_Controller = .init()
														alertController.title = String(key: "list.import.alert.title")
														alertController.add(UIImage(named:"placeholder_lists"))
														alertController.add(String(key: "list.import.alert.content"))
														alertController.addDismissButton()
														alertController.present()
													}
												}
											}
										}
									}
								}
							}
							else {
								
								LY_Alert_Controller.present(LY_Error(String(key: "list.import.error.content")))
							}
						}
					}
				}
			}
			else if let tabBarIndex = [
				
				(LY_TabBarController.Indexes.Lists,UNNotificationCategory.Category.Lists),
				(LY_TabBarController.Indexes.Menu,UNNotificationCategory.Category.Menu),
				(LY_TabBarController.Indexes.Inspirations,UNNotificationCategory.Category.Inspirations),
				(LY_TabBarController.Indexes.Account,UNNotificationCategory.Category.Account)
				
			].first(where: { $0.1.rawValue == category }) {
				
				LY_TabBarController.select(tabBarIndex.0)
				
				if let id = userInfo?["id"] as? String {
					
					UI.MainController.dismiss(animated: true) {
						
						if [.Lists,.Inspirations].contains(tabBarIndex.1) {
						
							let alertController = LY_Alert_Controller.presentLoading()
							
							let closure:((LY_List?,Error?)->Void) = { list, error in
								
								alertController.close {
									
									if let error = error {
										
										LY_Alert_Controller.present(error)
									}
									else if let list = list {
										
										if tabBarIndex.1 == .Lists {
											
											let viewController:LY_Lists_Custom_Detail_ViewController = .init()
											viewController.list = list
											UI.MainController.navigationController?.pushViewController(viewController, animated: true)
										}
										else if tabBarIndex.1 == .Inspirations {
											
											let viewController:LY_Lists_Inspirations_Detail_ViewController = .init()
											viewController.list = list
											UI.MainController.navigationController?.pushViewController(viewController, animated: true)
										}
									}
								}
							}
							
							if tabBarIndex.1 == .Lists {
								
								LY_List.getCustom(id,closure)
							}
							else if tabBarIndex.1 == .Inspirations {
								
								LY_List.getInspiration(id,closure)
							}
						}
					}
				}
			}
		}
	}
}
