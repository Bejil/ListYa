//
//  LY_Lists_Inspirations_Detail_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 09/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Inspirations_Detail_ViewController : LY_Lists_Detail_ViewController {
	
	public override var list: LY_List? {
		
		didSet {
			
			updateNavigationButtons()
		}
	}
	
	private lazy var voteDownButton:LY_Button = {
		
		$0.snp.removeConstraints()
		$0.titleFont = Fonts.Navigation.Button
		$0.showTouchEffect = false
		return $0
		
	}(LY_Button() { [weak self] button in
		
		self?.list?.addVote(false, { error in
			
			if let error = error {
				
				LY_Alert_Controller.present(error)
			}
			else {
				
				LY_AlertView.present(title: String(key: "-1"), preset: .custom(UIImage(systemName: "hand.thumbsdown")!))
				button?.pulse()
				self?.updateNavigationButtons()
			}
		})
	})
	private lazy var voteUpButton:LY_Button = {
		
		$0.snp.removeConstraints()
		$0.titleFont = Fonts.Navigation.Button
		$0.showTouchEffect = false
		return $0
		
	}(LY_Button() { [weak self] button in
		
		self?.list?.addVote(true, { error in
			
			if let error = error {
				
				LY_Alert_Controller.present(error)
			}
			else {
				
				LY_AlertView.present(title: String(key: "+1"), preset: .custom(UIImage(systemName: "hand.thumbsup")!))
				button?.pulse()
				self?.updateNavigationButtons()
			}
		})
	})
	private lazy var favoriteButton:LY_Button = {
		
		$0.style = .transparent
		$0.snp.removeConstraints()
		$0.showTouchEffect = false
		return $0
		
	}(LY_Button() { [weak self] button in
		
		let favoriteState = self?.list?.isInspirationsFavorite ?? false
		
		if favoriteState {
			
			self?.list?.deleteInspirationsFavorite({ [weak self] error in
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					LY_AlertView.present(title: String(key: "lists.inspirations.tip.favorite.delete.success"), preset: .custom(UIImage(systemName: "star.slash")!))
					self?.updateNavigationButtons()
				}
			})
		}
		else {
			
			self?.list?.saveInspirationsFavorite({ [weak self] error in
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					LY_AlertView.present(title: String(key: "lists.inspirations.tip.favorite.add.success"), preset: .custom(UIImage(systemName: "star")!))
					self?.updateNavigationButtons()
				}
			})
		}
	})
	private lazy var bannerView = LY_Ads.shared.presentBanner(LY_Ads.Identifiers.Banner.InspirationDetail, self)
	
	public override func loadView() {
		
		super.loadView()
		
		navigationItem.rightBarButtonItems = [
			
			.init(customView: favoriteButton),
			.init(customView: voteDownButton),
			.init(customView: voteUpButton),
			navigationItem.rightBarButtonItem
			
		].compactMap({ $0 })
		
		placeholderView.title = nil
		placeholderView.image = UIImage(named: "placeholder_empty")
		placeholderView.addLabel(String(key: "list.placeholder.label"))
		
		tableView.allowsSelection = false
		tableView.register(LY_List_Suggestions_Consumable_TableViewCell.self, forCellReuseIdentifier: LY_List_Suggestions_Consumable_TableViewCell.identifier)
		
		descriptionView.addGestureRecognizer(UITapGestureRecognizer(block: { [weak self] _ in
			
			let viewController:LY_Lists_Inspirations_Detail_Description_ViewController = .init()
			viewController.list = self?.list
			UI.MainController.present(LY_NavigationController(rootViewController: viewController), animated: true)
		}))
		
		let copyButton:LY_Button = .init(String(key: "inspirations.copy.button")) { [weak self] button in
			
			button?.isLoading = true
			
			LY_Ads.shared.presentRewardedInterstitial(LY_Ads.Identifiers.FullScreen.InspirationCopy) { [weak self] in
				
				button?.isLoading = false
				
				self?.list?.uid = LY_Account.shared.user?.uid
				self?.list?.isOwner = true
				self?.list?.saveCustom({ error in
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						LY_AlertView.present(title: String(key: "list.copy.success.alert"), preset: .done)
					}
				})
			}
		}
		copyButton.titleFont = Fonts.Button.Title.withSize(Fonts.Size)
		buttonsStackView.addArrangedSubview(copyButton)
		
		let addButton:LY_Button = .init(String(key: "inspirations.add.button")) { [weak self] button in
			
			button?.isLoading = true
			
			LY_Ads.shared.presentRewardedInterstitial(LY_Ads.Identifiers.FullScreen.InspirationAdd) { [weak self] in
				
				button?.isLoading = false
				button?.isLoading = true
				
				LY_List.getAllCustom { [weak self] lists, error in
					
					button?.isLoading = false
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						let lc_lists = lists?.filter({ $0 != self?.list })
						
						if lc_lists?.isEmpty ?? true {
							
							LY_Alert_Controller.present(LY_Error("placeholder.empty.content"))
						}
						else {
							
							let alertController:LY_Alert_Controller = .init()
							alertController.title = String(key: "consumable.alert.copy.title")
							alertController.add(String(key: "consumable.alert.copy.content"))
							
							lc_lists?.forEach({ list in
								
								let button = alertController.addButton(title: list.fullName) { button in
									
									button?.isLoading = true
									
									self?.list?.consumables.compactMap({ $0 }).forEach({ consumable in
										
										if let existingConsumable = list.consumables.first(where: { $0 == consumable }) {
											
											existingConsumable.quantity = (existingConsumable.quantity ?? 0) + (consumable.quantity ?? 0)
										}
										else {
											
											list.consumables.append(consumable)
										}
										
										list.updateCustom { error in
											
											button?.isLoading = false
											
											alertController.close {
												
												if let error = error {
													
													LY_Alert_Controller.present(error)
												}
												else {
													
													LY_AlertView.present(title: String(key: "list.add.success.alert"), preset: .done)
												}
											}
										}
									})
								}
								button.configuration?.baseBackgroundColor = list.color?.color.withAlphaComponent(0.25)
							})
							
							alertController.addCancelButton()
							alertController.present(as: .Sheet)
						}
					}
				}
			}
		}
		addButton.titleFont = Fonts.Button.Title.withSize(Fonts.Size)
		buttonsStackView.addArrangedSubview(addButton)
		
		if let bannerView = bannerView {
			
			stackView.addArrangedSubview(bannerView)
		}
		
		NotificationCenter.add(.updateInAppPurchaseRemoveAds) { [weak self] _ in
			
			self?.updateBannerView()
		}
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		updateBannerView()
	}
	
	private func updateBannerView() {
		
		UIView.animate {
			
			self.bannerView?.isHidden = UserDefaults.get(.inAppRemoveAds) as? Bool ?? false
			self.bannerView?.alpha = self.bannerView?.isHidden ?? false ? 0.0 : 1.0
			self.bannerView?.superview?.layoutIfNeeded()
		}
	}
	
	private func updateNavigationButtons() {
		
		let downVotesCount = list?.votesDownCount ?? 0
		voteDownButton.title =  ["👎",downVotesCount > 0 ? downVotesCount > 999 ? String(key: "lists.inspirations.vote.max") : "\(downVotesCount)" : nil].compactMap({ $0 }).joined(separator: " ")
		voteDownButton.style = !(list?.hasVotedDown ?? false) ? .transparent : .solid
		voteDownButton.configuration?.contentInsets = .init(horizontal: UI.Margins/2, vertical: UI.Margins/3)
		
		let upVotesCount = list?.votesUpCount ?? 0
		voteUpButton.title = ["👍",upVotesCount > 0 ? upVotesCount > 999 ? String(key: "lists.inspirations.vote.max") : "\(upVotesCount)" : nil].compactMap({ $0 }).joined(separator: " ")
		voteUpButton.style = !(list?.hasVotedUp ?? false) ? .transparent : .solid
		voteUpButton.configuration?.contentInsets = .init(horizontal: UI.Margins/2, vertical: UI.Margins/3)
		
		let favoriteState = list?.isInspirationsFavorite ?? false
		favoriteButton.image = UIImage(systemName: favoriteState ? "star.slash" : "star")?.applyingSymbolConfiguration(.init(scale: .small))
		favoriteButton.configuration?.contentInsets = .init(horizontal: UI.Margins/2, vertical: UI.Margins/3)
	}
}

extension LY_Lists_Inspirations_Detail_ViewController {
	
	public override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		if let cell = super.tableView(tableView, cellForRowAt: indexPath) as? LY_List_Suggestions_Consumable_TableViewCell {
			
			cell.consumable = list?.consumables.filter({ $0.status?.rawValue ?? 0 == indexPath.section })[indexPath.row]
			cell.copyHandler = { [weak self] consumable in
				
				if let consumable = consumable {
					
					let alertController = LY_Alert_Controller.presentLoading()
					
					LY_List.getAllCustom { [weak self] lists, error in
						
						alertController.close() {
							
							if let error = error {
								
								LY_Alert_Controller.present(error)
							}
							else {
								
								let lc_lists = lists?.filter({ $0 != self?.list })
								
								if lc_lists?.isEmpty ?? true {
									
									LY_Alert_Controller.present(LY_Error("placeholder.empty.content"))
								}
								else {
									
									let alertController:LY_Alert_Controller = .init()
									alertController.title = String(key: "consumable.alert.copy.title")
									alertController.add(String(key: "consumable.alert.copy.content"))
									
									lc_lists?.forEach({ list in
										
										let button = alertController.addButton(title: list.fullName) { button in
											
											button?.isLoading = true
											
											if let existingConsumable = list.consumables.first(where: { $0 == consumable }) {
												
												existingConsumable.quantity = (existingConsumable.quantity ?? 0) + (consumable.quantity ?? 0)
											}
											else {
												
												list.consumables.append(consumable)
											}
											
											list.updateCustom { error in
												
												button?.isLoading = false
												
												alertController.close {
													
													if let error = error {
														
														LY_Alert_Controller.present(error)
													}
													else {
														
														LY_AlertView.present(title: String(key: "list.add.success.alert"), preset: .done)
													}
												}
											}
										}
										button.configuration?.baseBackgroundColor = list.color?.color.withAlphaComponent(0.25)
									})
									
									alertController.addCancelButton()
									alertController.present(as: .Sheet)
								}
							}
						}
					}
				}
			}
			
			return cell
		}
		
		return super.tableView(tableView, cellForRowAt: indexPath)
	}
	
	public func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
		
		return UIContextMenuConfiguration.init(identifier: indexPath as NSIndexPath, previewProvider: { () -> UIViewController? in
			
			return nil
			
		}) { (suggestedActions) -> UIMenu? in
			
			let cell = tableView.cellForRow(at: indexPath) as? LY_List_Suggestions_Consumable_TableViewCell
			return cell?.menu
		}
	}
	
	public func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		
		let cell = tableView.cellForRow(at: indexPath) as? LY_List_Suggestions_Consumable_TableViewCell
		return cell?.trailingSwipeActionsConfiguration
	}
}
