//
//  LY_Lists_Inspirations_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 09/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Inspirations_ViewController : LY_Lists_ViewController {
	
	public override var lists: [LY_List]? {
		
		didSet {
			
			let state = lists?.isEmpty ?? true
			
			tableView.headerView = state || tipView.state ? nil : tipView
			
			navigationItem.rightBarButtonItems = [searchBarButtonItem, LY_User.current?.isAdmin ?? false ? editButtonItem : nil, state ? nil : .init(title: String(key: "lists.inspirations.sort.button"), menu: UIMenu(title: String(key: "lists.inspirations.sort.title"), children: [
				
				UIAction(title: String(key: "lists.inspirations.sort.creationDate"), image: UIImage(systemName: "calendar.badge.plus"), handler: { [weak self] _ in
					
					self?.lists = self?.lists?.sorted(by: { $0.creationDate > $1.creationDate })
				}),
				UIAction(title: String(key: "lists.inspirations.sort.name"), image: UIImage(systemName: "textformat"), handler: { [weak self] _ in
					
					self?.lists = self?.lists?.sorted(by: { $0.name ?? "" < $1.name ?? "" })
				}),
				UIMenu(title: String(key: "lists.inspirations.sort.style"), image: UIImage(systemName: "fork.knife"), children: LY_List.Tag.Style.allCases.filter({ $0 != .Custom }).compactMap({ style in
					
					UIAction(title: style.name, handler: { [weak self] _ in
						
						self?.lists = self?.lists?.sorted(by: { $0.tag?.style == style && $1.tag?.style != style })
					})
				})),
				UIMenu(title: String(key: "lists.inspirations.sort.diet"), image: UIImage(systemName: "ruler"), children: LY_List.Diet.allCases.compactMap({ diet in
					
					UIAction(title: diet.name, handler: { [weak self] _ in
						
						self?.lists = self?.lists?.sorted(by: { $0.diet == diet && $1.diet != diet })
					})
				})),
				UIAction(title: String(key: "lists.inspirations.sort.votes"), image: UIImage(systemName: "hand.thumbsup"), handler: { [weak self] _ in
					
					self?.lists = self?.lists?.sorted(by: { $0.votes?.filter({ $0.isUp ?? false }).count ?? 0 > $1.votes?.filter({ $0.isUp ?? false }).count ?? 0 })
				}),
				UIAction(title: String(key: "lists.inspirations.sort.favorites"), image: UIImage(systemName: "star"), handler: { [weak self] _ in
					
					self?.lists = self?.lists?.sorted(by: { ($0.isInspirationsFavorite ?? false) && !($1.isInspirationsFavorite ?? false) })
				})
			]))].compactMap({ $0 })
		}
	}
	private lazy var tipView:LY_List_Inspiration_Favorite_Tip_View = .init()
	private lazy var bannerView = LY_Ads.shared.presentBanner(LY_Ads.Identifiers.Banner.InspirationList, self)
	
	public override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
		
		super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
		
		tabBarItem = .init(title: String(key: "tabBar.inspirations"), image: UIImage(systemName: "lightbulb.2"), tag: LY_TabBarController.Indexes.Inspirations.rawValue)
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func loadView() {
		
		super.loadView()
		
		navigationItem.title = String(key: "inspirations.title")
		navigationItem.leftBarButtonItem = .init(title: String(key: "inspirations.favorites"), primaryAction: .init(handler: { _ in
			
			UI.MainController.present(LY_NavigationController(rootViewController: LY_Lists_Inspirations_Favorites_ViewController()), animated: true)
		}))
		
		tableView.register(LY_List_Inspiration_TableViewCell.self, forCellReuseIdentifier: LY_List_Inspiration_TableViewCell.identifier)
		
		if let bannerView = bannerView {
			
			stackView.addArrangedSubview(bannerView)
		}
		
		NotificationCenter.add(.updateListsInspirationsFavorites) { [weak self] _ in
			
			self?.launchRequest()
		}
		
		NotificationCenter.add(.updateInAppPurchaseRemoveAds) { [weak self] _ in
			
			self?.updateBannerView()
		}
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		updateBannerView()
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		tableView.setEditing(editing, animated: true)
	}
	
	private func updateBannerView() {
		
		UIView.animate {
			
			self.bannerView?.isHidden = !LY_Ads.shared.shouldDisplayAd
			self.bannerView?.alpha = self.bannerView?.isHidden ?? false ? 0.0 : 1.0
			self.bannerView?.superview?.layoutIfNeeded()
		}
	}
	
	override public func launchRequest() {
		
		super.launchRequest()
		
		view.showPlaceholder(.Loading)
		
		LY_List.getAllInspirations { [weak self] inspirations, error in
			
			self?.view.dismissPlaceholder()
			
			if let error = error {
				
				self?.view.showPlaceholder(.Error,error) { [weak self] _ in
					
					self?.view.dismissPlaceholder()
					self?.launchRequest()
				}
			}
			else {
				
				self?.lists = inspirations
			}
		}
	}
	
	public override func search() {
		
		super.search()
		
		UI.MainController.present(LY_NavigationController(rootViewController: LY_Lists_Inspirations_Search_ViewController()), animated: true)
	}
}

extension LY_Lists_Inspirations_ViewController {
	
	public override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		let cell = tableView.dequeueReusableCell(withIdentifier: LY_List_Inspiration_TableViewCell.identifier, for: indexPath) as! LY_List_Inspiration_TableViewCell
		cell.list = lists?[indexPath.row]
		cell.favoriteHandler = { [weak self] in
			
			self?.lists = self?.lists
		}
		cell.deleteHandler = { [weak self] in
			
			self?.lists?.removeAll(where: { $0 == cell.list })
		}
		cell.updateHandler = { [weak self] in
			
			self?.lists = self?.lists
		}
		return cell
	}
	
	public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		
		tableView.deselectRow(at: indexPath, animated: true)
		
		let viewController:LY_Lists_Inspirations_Detail_ViewController = .init()
		viewController.list = lists?[indexPath.row]
		navigationController?.pushViewController(viewController, animated: true)
	}
	
	public func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
		
		return UIContextMenuConfiguration.init(identifier: indexPath as NSIndexPath, previewProvider: { () -> UIViewController? in
			
			return nil
			
		}) { (suggestedActions) -> UIMenu? in
			
			let cell = tableView.cellForRow(at: indexPath) as? LY_List_Inspiration_TableViewCell
			return cell?.menu
		}
	}
	
	public func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		
		let cell = tableView.cellForRow(at: indexPath) as? LY_List_Inspiration_TableViewCell
		return cell?.trailingSwipeActionsConfiguration
	}
}
