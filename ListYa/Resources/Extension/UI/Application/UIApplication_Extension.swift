//
//  UIApplication_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 19/03/2023.
//

import Foundation
import UIKit

extension UIApplication {
	
	public func topMostViewController() -> UIViewController? {
		
		return UIApplication.shared.connectedScenes.flatMap { ($0 as? UIWindowScene)?.windows ?? [] }.first { $0.isKeyWindow }?.rootViewController?.topMostViewController()
	}
	
	public enum FeedbackType : String {
		
		case Error = "Error"
		case Success = "Success"
		case On = "On"
		case Off = "Off"
	}
	
	public static func feedBack(_ type:FeedbackType) {
		
		if type == .On || type == .Off {
			
			UIImpactFeedbackGenerator(style: .medium).impactOccurred()
		}
		else {
			
			UINotificationFeedbackGenerator().notificationOccurred(type == .Success ? .success : .error)
		}
	}
	
	public static func hideKeyboard(){
		
		UIApplication.shared.sendAction(#selector(resignFirstResponder), to: nil, from: nil, for: nil)
	}
	
	public static func wait(_ delay:Double = 0.3, _ completion:(()->Void)?) {
		
		DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
			
			completion?()
		}
	}
}
