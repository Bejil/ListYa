//
//  AppDelegate.swift
//  ListYa
//
//  Created by BLIN Michael on 17/03/2023.
//

import UIKit
import IQKeyboardManagerSwift
import UserMessagingPlatform

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
	
	var window: UIWindow?
	
	func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
		
		LY_Firebase.shared.start()
		_ = LY_Account.shared
		
		updateNotifications()
		
		IQKeyboardManager.shared.enable = true
		IQKeyboardManager.shared.toolbarTintColor = Colors.Button.Primary.Background
		
		application.shortcutItems = UIApplicationShortcutItem.all
		(launchOptions?[UIApplication.LaunchOptionsKey.shortcutItem] as? UIApplicationShortcutItem)?.handle()
		
		window = UIWindow(frame: UIScreen.main.bounds)
		window?.backgroundColor = Colors.Background.Application
		window?.rootViewController = LY_TabBarController()
		window?.makeKeyAndVisible()
		
		let parameters = UMPRequestParameters()
		parameters.tagForUnderAgeOfConsent = false
		
		UMPConsentInformation.sharedInstance.requestConsentInfoUpdate(with: parameters) { [weak self] _ in
			
			UMPConsentForm.load { [weak self] form, _ in
				
				if UMPConsentInformation.sharedInstance.consentStatus == .obtained {
					
					LY_Ads.shared.start()
					self?.presentAdAppOpening()
				}
				else if UMPConsentInformation.sharedInstance.consentStatus == .unknown {
					
					form?.present(from: UI.MainController)
				}
			}
		}
		
		return true
	}
	
	func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
		
		if let host = url.host {
			
			let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
			let userInfo = components?.queryItems?.reduce(into: [String: String]()) { $0[$1.name] = $1.value }
			
			LY_UrlScheme.manage(category:host, action:UNNotificationAction.Identifiers.Confirm.rawValue, userInfo:userInfo)
		}
		
		return LY_Firebase.shared.handle(url)
	}
	
	func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
		
		shortcutItem.handle()
	}
	
	func applicationWillEnterForeground(_ application: UIApplication) {
		
		updateNotifications()
		presentAdAppOpening()
	}
	
	func applicationDidEnterBackground(_ application: UIApplication) {
		
		updateNotifications()
		LY_Notifications.shared.scheduleWelcome()
		LY_Notifications.shared.scheduleWalkingDead()
	}
	
	private func presentAdAppOpening() {
		
		LY_Ads.shared.presentAppOpening()
	}
	
	private func updateNotifications() {
		
		LY_Notifications.shared.cancel([LY_Notifications.Identifiers.Welcome.rawValue,LY_Notifications.Identifiers.WalkingDead.rawValue,LY_Notifications.Identifiers.Menu.rawValue])
		
		LY_List.getAllCustom { lists, _ in
			
			lists?.forEach({ list in
				
				list.scheduleDates?.forEach({
					
					LY_Notifications.shared.scheduleMenu(list,$0)
				})
			})
		}
	}
}
