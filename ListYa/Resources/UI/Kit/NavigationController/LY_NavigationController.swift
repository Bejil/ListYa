//
//  LY_NavigationController.swift
//  ListYa
//
//  Created by BLIN Michael on 20/03/2023.
//

import Foundation
import UIKit

public class LY_NavigationController: UINavigationController {
	
	public override var preferredStatusBarStyle: UIStatusBarStyle {
		
		return visibleViewController?.preferredStatusBarStyle ?? .lightContent
	}
	public override var childForStatusBarStyle: UIViewController? {
		
		return nil
	}
	
	public override func loadView() {
		
		super.loadView()
		
		navigationBar.prefersLargeTitles = true
		
		let appearance = UINavigationBarAppearance()
		appearance.backgroundColor = Colors.Navigation.Background
		
		let largeTitleTextAttributes: [NSAttributedString.Key: Any] = [.font: Fonts.Navigation.Title.Large as Any, .foregroundColor: Colors.Navigation.Title as Any]
		appearance.largeTitleTextAttributes = largeTitleTextAttributes
		
		let titleAttributes: [NSAttributedString.Key: Any] = [.font: Fonts.Navigation.Title.Small as Any, .foregroundColor: Colors.Navigation.Title as Any]
		appearance.titleTextAttributes = titleAttributes
		
		let buttonAttributes: [NSAttributedString.Key: Any] = [.font: Fonts.Navigation.Button as Any, .foregroundColor: Colors.Navigation.Button as Any]
		appearance.buttonAppearance.normal.titleTextAttributes = buttonAttributes
		appearance.doneButtonAppearance.normal.titleTextAttributes = buttonAttributes
		
		UINavigationBar.appearance().tintColor = Colors.Navigation.Button
		UINavigationBar.appearance().standardAppearance = appearance
		UINavigationBar.appearance().compactAppearance = appearance
		
		let lc_appearance = appearance.copy()
		lc_appearance.shadowImage = .init()
		lc_appearance.shadowColor = nil
		
		UINavigationBar.appearance().scrollEdgeAppearance = lc_appearance
	}
}
