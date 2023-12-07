//
//  LY_Notifications.swift
//  ListYa
//
//  Created by BLIN Michael on 24/06/2022.
//

import Foundation
import UIKit
import UserNotifications

public class LY_Notifications : NSObject {
	
	public enum Identifiers:String {
		
		case WalkingDead = "notificationsWalkingDead"
		case Welcome = "notificationsWelcome"
		case Menu = "notificationsMenu"
	}
	
	static let shared:LY_Notifications = .init()
	private var notificationCenter:UNUserNotificationCenter = .current()
	
	public override init() {
		
		super.init()
		
		notificationCenter.delegate = self
		notificationCenter.setNotificationCategories(UNNotificationCategory.all)
	}
	
	public func check(withCapping capping:Bool = false, andCompletion completion:((Error?)->Void)? = nil) {
		
		if capping {
			
			if let date = UserDefaults.get(.notifications) as? Date {
				
				let calendar = Calendar.current
				let date1 = calendar.startOfDay(for: date)
				let date2 = calendar.startOfDay(for: Date())
				
				let components = calendar.dateComponents([.day], from: date1, to: date2)
				
				if let day = components.day, day > 2  {
					
					check(withCapping:false, andCompletion:completion)
				}
			}
			else{
				
				check(withCapping:false, andCompletion:completion)
			}
			
			UserDefaults.set(Date(), .notifications)
		}
		else{
			
			LY_Authorizations.shared.askIfNeeded(.notifications) { _ in
				
				completion?(nil)
			}
		}
	}
	
	public func requestAuthorization(_ completion:((Bool)->Void)?) {
		
		notificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
			
			DispatchQueue.main.async {
				
				let status = granted && error == nil
				
				completion?(status)
			}
		}
	}
	
	public func manageNotification(with category:String?, _ action:String?, and userInfo:[AnyHashable : Any]?) {
		
		if action != UNNotificationAction.Identifiers.Dismiss.rawValue {
			
			LY_UrlScheme.manage(category: category, userInfo: userInfo)
		}
	}
	
	public func isScheduled(_ identifier:String?, _ completion:((Bool)->Void)?) {
		
		notificationCenter.getPendingNotificationRequests { requests in
			
			DispatchQueue.main.async {
				
				completion?(requests.contains(where: { $0.identifier == identifier }))
			}
		}
	}
	
	public func schedule(_ request:UNNotificationRequest) {
		
		cancel([request.identifier])
		
		notificationCenter.add(request) { error in
			
			if let error = error {
				
				LY_Alert_Controller.present(error)
			}
		}
	}
	
	public func cancel(_ identifiers:[String]?) {
		
		if let identifiers = identifiers {
			
			notificationCenter.removePendingNotificationRequests(withIdentifiers: identifiers)
		}
	}
	
	public func scheduleWelcome() {
		
		if !(UserDefaults.get(.welcomeNotification) as? Bool ?? false) {
			
			UserDefaults.set(true, .welcomeNotification)
			
			let content:UNMutableNotificationContent = .init()
			content.title = String(key: "notifications.welcome.title")
			content.body = String(key: "notifications.welcome.content")
			content.sound = UNNotificationSound.default
			content.categoryIdentifier = UNNotificationCategory.Category.Lists.rawValue
			
			let trigger:UNTimeIntervalNotificationTrigger = .init(timeInterval: Date().timeIntervalSinceNow + (15*60), repeats: false)
			
			let request:UNNotificationRequest = .init(identifier: LY_Notifications.Identifiers.Welcome.rawValue, content: content, trigger: trigger)
			schedule(request)
		}
	}
	
	public func scheduleWalkingDead() {
		
		let content:UNMutableNotificationContent = .init()
		content.title = String(key: "notifications.walkingDead.title")
		content.body = String(key: "notifications.walkingDead.content")
		content.sound = UNNotificationSound.default
		content.categoryIdentifier = UNNotificationCategory.Category.Lists.rawValue
		
		let trigger:UNTimeIntervalNotificationTrigger = .init(timeInterval: Date().timeIntervalSinceNow + (2*24*60*60), repeats: false)
		
		let request:UNNotificationRequest = .init(identifier: LY_Notifications.Identifiers.WalkingDead.rawValue, content: content, trigger: trigger)
		schedule(request)
	}
	
	public func cancelMenu(_ list:LY_List?) {
		
		cancel([[LY_Notifications.Identifiers.Menu.rawValue,list?.id].compactMap({ $0 }).joined(separator: "_")])
	}
	
	public func scheduleMenu(_ list:LY_List?, _ dates:LY_List.ScheduleDate) {
		
		if let list = list, let date = dates.start/*, date.timeIntervalSinceNow > 15*60*/ {
			
			var initialDate = Date(timeIntervalSinceNow: date.timeIntervalSinceNow - (15*60))
			
			while true {
				
				if initialDate > Date() && list.isDateMatchingSchedule(initialDate) != nil {
					
					break
				}
				
				initialDate = Calendar.current.date(byAdding: .day, value: 1, to: initialDate) ?? Date()
			}
			
			let closure:(((Date)->Void)) = { [weak self] date in
				
				if date > Date() {
					
					let content:UNMutableNotificationContent = .init()
					content.title = list.fullName
					content.body = String(key: "notifications.menu.content")
					content.sound = UNNotificationSound.default
					content.categoryIdentifier = UNNotificationCategory.Category.Lists.rawValue
					content.userInfo = ["id":list.id].compactMapValues({ $0 })
					
					let trigger:UNTimeIntervalNotificationTrigger = .init(timeInterval: date.timeIntervalSinceNow, repeats: false)
					
					let request:UNNotificationRequest = .init(identifier: [LY_Notifications.Identifiers.Menu.rawValue,list.id].compactMap({ $0 }).joined(separator: "_"), content: content, trigger: trigger)
					self?.schedule(request)
				}
			}
			
			switch dates.recurrence {
			case .never, .none:
				
				closure(initialDate)
				
			case .daily:
				
				(0..<64).compactMap({ Calendar.current.date(byAdding: .day, value: $0, to: initialDate) }).forEach({ closure($0) })
				
			case .weekly:
				
				(0..<64).compactMap({ Calendar.current.date(byAdding: .day, value: $0*7, to: initialDate) }).forEach({ closure($0) })
				
			case .monthly:
				
				(0..<64).compactMap({ Calendar.current.date(byAdding: .month, value: $0, to: initialDate) }).forEach({ closure($0) })
				
			case .annually:
				
				(0..<64).compactMap({ Calendar.current.date(byAdding: .year, value: $0, to: initialDate) }).forEach({ closure($0) })
			}
		}
	}
}

extension LY_Notifications : UNUserNotificationCenterDelegate {
	
	public func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
		
		completionHandler([.banner, .list, .sound, .badge])
	}
	
	public func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
		
		let categoryIdentifier = response.notification.request.content.categoryIdentifier
		let actionIdentifier = response.actionIdentifier
		let userInfo = response.notification.request.content.userInfo
		
		manageNotification(with: categoryIdentifier, actionIdentifier, and: userInfo)
		
		completionHandler()
	}
}
