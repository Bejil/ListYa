//
//  UIViewController_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 19/03/2023.
//

import Foundation
import UIKit

extension UIViewController {
	
	func topMostViewController() -> UIViewController {
		
		if let presented = self.presentedViewController {
			
			return presented.topMostViewController()
		}
		
		if let navigation = self as? UINavigationController {
			
			return navigation.visibleViewController?.topMostViewController() ?? navigation
		}
		
		if let tab = self as? UITabBarController {
			
			return tab.selectedViewController?.topMostViewController() ?? tab
		}
		
		return self
	}
}
