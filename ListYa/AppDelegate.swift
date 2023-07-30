//
//  AppDelegate.swift
//  ListYa
//
//  Created by BLIN Michael on 17/03/2023.
//

import UIKit
import IQKeyboardManagerSwift

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
	
	var window: UIWindow?
	
	func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
		
		LY_Firebase.shared.start()
		LY_Ads.shared.start()
		
		LY_Notifications.shared.cancelAll()
		
		IQKeyboardManager.shared.enable = true
		IQKeyboardManager.shared.toolbarTintColor = Colors.Button.Primary.Background
		
		application.shortcutItems = UIApplicationShortcutItem.all
		(launchOptions?[UIApplication.LaunchOptionsKey.shortcutItem] as? UIApplicationShortcutItem)?.handle()
		
		window = UIWindow(frame: UIScreen.main.bounds)
		window?.backgroundColor = Colors.Background.Application
		window?.rootViewController = LY_TabBarController()
		window?.makeKeyAndVisible()
		
		presentAdAppOpening()
		
		_ = LY_Account.shared
		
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
		
		LY_Notifications.shared.cancelAll()
		presentAdAppOpening()
	}
	
	func applicationDidEnterBackground(_ application: UIApplication) {
		
		LY_Notifications.shared.scheduleWelcome()
		LY_Notifications.shared.scheduleWalkingDead()
	}
	
	private func presentAdAppOpening() {
		
		LY_Ads.shared.presentAppOpening()
	}
}

