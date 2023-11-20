//
//  LY_TabBarController.swift
//  ListYa
//
//  Created by BLIN Michael on 09/04/2021.
//

import UIKit
import SnapKit

public class LY_TabBarController : UITabBarController {
	
	public enum Indexes : Int {
		
		case Lists = 0
		case Menu = 1
		case Inspirations = 2
		case Account = 3
	}
	
	private lazy var indicatorView:UIView = {
		
		$0.backgroundColor = Colors.Primary
		$0.isUserInteractionEnabled = false
		$0.snp.makeConstraints { (make) in
			make.height.equalTo(3)
		}
		
		return $0
		
	}(UIView())
	
	public override func loadView() {
		
		super.loadView()
		
		tabBar.isOpaque = true
		
		let appearance = UITabBarAppearance()
		appearance.configureWithDefaultBackground()
		appearance.backgroundColor = Colors.Background.View
		
		appearance.compactInlineLayoutAppearance.normal.iconColor = Colors.Content.Text.withAlphaComponent(0.75)
		appearance.compactInlineLayoutAppearance.normal.titleTextAttributes = [.foregroundColor : Colors.Content.Text.withAlphaComponent(0.75) as Any, .font: Fonts.TabBar.Default]
		appearance.compactInlineLayoutAppearance.selected.iconColor = Colors.Primary
		appearance.compactInlineLayoutAppearance.selected.titleTextAttributes = [.foregroundColor : Colors.Primary as Any, .font: Fonts.TabBar.Selected]
		
		appearance.inlineLayoutAppearance.normal.iconColor = appearance.compactInlineLayoutAppearance.normal.iconColor
		appearance.inlineLayoutAppearance.normal.titleTextAttributes = appearance.compactInlineLayoutAppearance.normal.titleTextAttributes
		appearance.inlineLayoutAppearance.selected.iconColor = appearance.compactInlineLayoutAppearance.selected.iconColor
		appearance.inlineLayoutAppearance.selected.titleTextAttributes = appearance.compactInlineLayoutAppearance.selected.titleTextAttributes
		
		appearance.stackedLayoutAppearance.normal.iconColor = appearance.compactInlineLayoutAppearance.normal.iconColor
		appearance.stackedLayoutAppearance.normal.titleTextAttributes = appearance.compactInlineLayoutAppearance.normal.titleTextAttributes
		appearance.stackedLayoutAppearance.selected.iconColor = appearance.compactInlineLayoutAppearance.selected.iconColor
		appearance.stackedLayoutAppearance.selected.titleTextAttributes = appearance.compactInlineLayoutAppearance.selected.titleTextAttributes
		
		tabBar.standardAppearance = appearance
		tabBar.scrollEdgeAppearance = tabBar.standardAppearance
		tabBar.tintColor = .white
		
		viewControllers = [LY_NavigationController(rootViewController: LY_Lists_Custom_ViewController()),
						   LY_NavigationController(rootViewController: LY_Menu_ViewController()),
						   LY_NavigationController(rootViewController: LY_Lists_Inspirations_ViewController()),
						   LY_NavigationController(rootViewController: LY_Account_ViewController())]
		delegate = self
		
		tabBar.addSubview(indicatorView)
		
		indicatorView.snp.makeConstraints { (make) in
			make.left.equalToSuperview().inset(0)
			make.width.equalTo(0)
			make.top.equalTo(tabBar.snp.top)
		}
		
		UIApplication.wait { [weak self] in
			
			self?.selectedIndex = 0
		}
	}
	
	public func select(_ index:Indexes) {
		
		selectedIndex = index.rawValue
	}
	
	public override var selectedIndex: Int {
		
		didSet {
			
			selectIndex(selectedIndex)
		}
	}
	
	override public var childForStatusBarStyle: UIViewController? {
		
		return self.selectedViewController
	}
	
	public func view(atIndex index:Int) -> UIView? {
		
		let items = tabBar.subviews.filter({ $0.isUserInteractionEnabled }).sorted(by: { $0.frame.origin.x < $1.frame.origin.x })
		return items.count > index ? items[index] : nil
	}
	
	private func selectIndex(_ index:Int) {
		
		if indicatorView.superview != nil, let subview = view(atIndex: index), let imageView = subview.subviews.compactMap({ $0 as? UIImageView }).first {
			
			UIApplication.feedBack(.On)
			imageView.pulse(Colors.Button.Primary.Background)
			
			UIView.animate(withDuration: 0.3, delay: 0.0, options: .curveEaseInOut) {

				self.indicatorView.snp.updateConstraints { (make) in
					make.left.equalToSuperview().inset(subview.frame.origin.x + imageView.frame.origin.x - (UI.Margins / 2))
					make.width.equalTo(imageView.frame.size.width + UI.Margins)
				}
				self.tabBar.layoutIfNeeded()
			}
		}
	}
	
	public static func select(_ index:Indexes) {
		
		UI.MainController.dismiss(animated: true, completion: {
			
			(UI.MainController.tabBarController as? LY_TabBarController)?.select(index)
			UI.MainController.navigationController?.popToRootViewController(animated: false)
		})
	}
}

extension LY_TabBarController : UITabBarControllerDelegate {
	
	public func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
		
		if let index = viewControllers?.firstIndex(of: viewController) {
			
			selectIndex(index)
		}
		
		return true
	}
}
