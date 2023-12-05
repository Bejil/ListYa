//
//  LY_Lists_Inspirations_Detail_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 09/05/2023.
//

import Foundation
import UIKit
import FirebaseFirestore

public class LY_Lists_Inspirations_Detail_ViewController : LY_Lists_Detail_ViewController {
	
	public override var list: LY_List? {
		
		didSet {
			
			updateNavigationButtons()
			
			descriptionView.isHidden = list?.pictureUrl?.isEmpty ?? true && list?.description?.isEmpty ?? true && !(LY_User.current?.isAdmin ?? false)
			personsStackView.isEditing = LY_User.current?.isAdmin ?? false
			
			if listener == nil {
				
				listener = list?.listenInspiration() { [weak self] list, change in
					
					if change == .modified && !(self?.isEditing ?? true) {
						
						self?.list = list
					}
					else if change == .removed {
						
						self?.navigationController?.popViewController(animated: true)
					}
				}
			}
		}
	}
	private var listener:ListenerRegistration?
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
	private lazy var selectAllButton:LY_Button = {
		
		$0.style = .tinted
		$0.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-3)
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins, vertical: UI.Margins/2)
		return $0
		
	}(LY_Button())
	private lazy var deleteButton:LY_Button = {
		
		$0.image = UIImage(systemName: "trash")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.isDelete = true
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins/3)
		$0.setContentHuggingPriority(.defaultHigh, for: .horizontal)
		return $0
		
	}(LY_Button(){ [weak self] _ in
		
		self?.delete()
	})
	private lazy var editStackView:UIStackView = {
		
		$0.isHidden = true
		$0.axis = .horizontal
		$0.alignment = .center
		$0.isLayoutMarginsRelativeArrangement = true
		$0.layoutMargins = .init(UI.Margins)
		$0.spacing = UI.Margins/2
		$0.addLine(position: .top)
		
		let button:LY_Button = .init() { [weak self] _ in
			
			self?.addConsumable()
		}
		button.image = UIImage(systemName: "plus")?.applyingSymbolConfiguration(.init(scale: .small))
		button.configuration?.contentInsets = .init(horizontal: UI.Margins/3)
		button.setContentHuggingPriority(.defaultHigh, for: .horizontal)
		$0.addArrangedSubview(button)
		
		return $0
		
	}(UIStackView(arrangedSubviews: [selectAllButton,deleteButton]))
	private lazy var bannerView = LY_Ads.shared.presentBanner(LY_Ads.Identifiers.Banner.InspirationDetail, self)
	
	public override func loadView() {
		
		super.loadView()
		
		isModal = true
		
		let shareButton:LY_Button = .init() { [weak self] _ in
			
			self?.list?.export()
		}
		shareButton.style = .transparent
		shareButton.snp.removeConstraints()
		shareButton.showTouchEffect = false
		shareButton.image = UIImage(systemName: "square.and.arrow.up")?.applyingSymbolConfiguration(.init(scale: .small))
		shareButton.configuration?.contentInsets = .init(horizontal: UI.Margins/2, vertical: UI.Margins/3)
		
		navigationItem.rightBarButtonItems = [
			
			LY_User.current?.isAdmin ?? false ? editButtonItem : nil,
			.init(customView: shareButton),
			.init(customView: favoriteButton),
			.init(customView: voteDownButton),
			.init(customView: voteUpButton)
			
		].compactMap({ $0 })
		
		placeholderView.title = nil
		placeholderView.image = UIImage(named: "placeholder_empty")
		placeholderView.addLabel(String(key: "list.placeholder.label"))
		
		tableView.register(LY_List_Inspiration_Consumable_TableViewCell.self, forCellReuseIdentifier: LY_List_Inspiration_Consumable_TableViewCell.identifier)
		tableView.allowsSelection = false
		tableView.allowsMultipleSelectionDuringEditing = true
		tableView.dragInteractionEnabled = true
		tableView.dragDelegate = self
		tableView.dropDelegate = self
		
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
				self?.list?.isPinned = false
				self?.list?.votes = nil
				self?.list?.isLocked = false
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
								button.style = .tinted
								button.configuration?.baseBackgroundColor = list.color?.color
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
		
		if LY_User.current?.isAdmin ?? false {
			
			stackView.addArrangedSubview(editStackView)
		}
		
		if let bannerView = bannerView {
			
			stackView.addArrangedSubview(bannerView)
		}
		
		NotificationCenter.add(.updateInAppPurchaseRemoveAds) { [weak self] _ in
			
			self?.updateBannerView()
		}
		
		personsStackView.stepper.addAction(.init(handler: { [weak self] _ in
			
			self?.personsStackView.stepper.showLoadingIndicatorView()
			
			self?.list?.persons = Int(self?.personsStackView.stepper.value ?? 0.0)
			self?.list?.updateInspirations { error in
				
				self?.personsStackView.stepper.dismissLoadingIndicatorView()
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
			}
			
		}), for: .valueChanged)
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		updateBannerView()
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		if LY_User.current?.isAdmin ?? false {
			
			tableView.setEditing(editing, animated: animated)
			
			updateEditButtons()
			
			UIView.animate {
				
				self.descriptionView.isHidden = editing
				self.descriptionView.alpha = self.descriptionView.isHidden ? 0.0 : 1.0
				self.descriptionView.superview?.layoutIfNeeded()
				
				self.buttonsStackView.isHidden = editing || self.list?.isLocked ?? false
				self.buttonsStackView.alpha = self.buttonsStackView.isHidden ? 0.0 : 1.0
				self.buttonsStackView.superview?.layoutIfNeeded()
				
				self.editStackView.isHidden = !editing
				self.editStackView.alpha = self.editStackView.isHidden ? 0.0 : 1.0
				self.editStackView.superview?.layoutIfNeeded()
			}
		}
	}
	
	private func addConsumable() {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = String(key: "consumable.alert.add.title")
		alertController.add(String(key: "consumable.alert.add.label"))
		
		let quantityStepper:LY_List_Custom_Consumable_Stepper = .init()
		quantityStepper.consumable = .init()
		
		let tagsView:LY_TagsView = .init()
		tagsView.isHidden = true
		
		let textField:LY_TextField = .init()
		textField.placeholder = String(key: "consumable.alert.add.textField.placeholder")
		textField.isMandatory = true
		textField.returnKeyType = .done
		
		let fillTagsView:(([LY_List.Consumable]?)->Void) = { consumables in
			
			tagsView.reset()
			tagsView.isHidden = consumables?.isEmpty ?? true
			
			consumables?.prefix(10).forEach({ consumable in
				
				if let name = consumable.name {
					
					let tag:LY_TagsView.Item = .init()
					tag.title = name
					tag.customData = consumable
					tag.handler = { _, _, _ in
						
						textField.text = consumable.name
						textField.changeHandler?(textField)
					}
					tagsView.add(tag)
				}
			})
		}
		
		let mostUsedClosure:(()->Void) = { [weak self] in
			
			fillTagsView(LY_List.Consumable.mostUsed?.filter({ !(self?.list?.consumables.contains($0) ?? false) }))
		}
		
		textField.returnHandler = { [weak self] textField in
			
			if let name = textField?.text, !name.isEmpty {
				
				textField?.becomeFirstResponder()
				
				let consumable:LY_List.Consumable = .init()
				consumable.name = name
				consumable.unit = quantityStepper.consumable?.unit
				consumable.quantity = quantityStepper.consumable?.quantity
				
				textField?.text = nil
				mostUsedClosure()
				
				quantityStepper.consumable = .init()
				
				if self?.list?.consumables.contains(consumable) ?? false {
					
					LY_AlertView.present(title: String(key: "consumable.alert.add.already.alert"), preset: .custom(UIImage(systemName: "exclamationmark.triangle")!))
				}
				else {
					
					self?.list?.consumables.append(consumable)
					self?.list?.updateInspirations({ [weak self] error in
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
						}
						else {
							
							LY_AlertView.present(title: String(key: "consumable.alert.add.success.alert"), preset: .done)
							
							self?.list = self?.list
						}
					})
				}
			}
		}
		
		let textFieldStackView:UIStackView = .init(arrangedSubviews: [textField,quantityStepper])
		textFieldStackView.axis = .horizontal
		textFieldStackView.spacing = UI.Margins
		textFieldStackView.alignment = .center
		alertController.add(textFieldStackView)
		
		mostUsedClosure()
		
		alertController.add(tagsView)
		
		let button:LY_Button = .init(String(key: "consumable.alert.add.button")) { _ in
			
			textField.returnHandler?(textField)
		}
		button.isEnabled = false
		
		let speechButton:LY_Button = .init() { [weak self] _ in
			
			alertController.close() { [weak self] in
				
				self?.speech()
			}
		}
		speechButton.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
		speechButton.image = UIImage(systemName: "mic")?.applyingSymbolConfiguration(.init(scale: .small))
		speechButton.configuration?.contentInsets = .zero
		speechButton.style = .tinted
		speechButton.snp.makeConstraints { make in
			make.size.equalTo(4*UI.Margins)
		}
		
		let ocrButton:LY_Button = .init() { [weak self] _ in
			
			alertController.close() {
				
				self?.ocr()
			}
		}
		ocrButton.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
		ocrButton.image = UIImage(systemName: "doc.viewfinder")?.applyingSymbolConfiguration(.init(scale: .small))
		ocrButton.configuration?.contentInsets = .zero
		ocrButton.style = .tinted
		ocrButton.snp.makeConstraints { make in
			make.size.equalTo(4*UI.Margins)
		}
		
		let buttonsStackView:UIStackView = .init(arrangedSubviews: [button,speechButton,ocrButton])
		buttonsStackView.axis = .horizontal
		buttonsStackView.spacing = UI.Margins
		buttonsStackView.alignment = .center
		buttonsStackView.distribution = .fillProportionally
		alertController.add(buttonsStackView)
		
		textField.changeHandler = { [weak self] textField in
			
			let isEmpty = textField?.text?.isEmpty ?? true
			button.isEnabled = !isEmpty
			
			if !isEmpty {
				
				fillTagsView(LY_User.current?.consumables.filter({
					
					$0.name != textField?.text &&
					$0.name?.folding(options: .diacriticInsensitive, locale: nil).localizedCaseInsensitiveContains((textField?.text ?? "").folding(options: .diacriticInsensitive, locale: nil)) ?? false &&
					!(self?.list?.consumables.contains($0) ?? true)
				}))
			}
			else {
				
				mostUsedClosure()
			}
		}
		
		alertController.addCancelButton()
		alertController.present(as: .Sheet) {
			
			textField.becomeFirstResponder()
		}
	}
	
	private func speech() {
		
		let viewController:LY_Speech_ViewController = .init()
		viewController.handler = { [weak self] consumables in
			
			if !(consumables?.isEmpty ?? true) {
				
				consumables?.forEach({ consumable in
					
					if let existingConsumable = self?.list?.consumables.first(where: { $0 == consumable }) {
						
						existingConsumable.quantity = (existingConsumable.quantity ?? 0) + (consumable.quantity ?? 0)
					}
					else {
						
						self?.list?.consumables.append(consumable)
					}
				})
				
				let alertController = LY_Alert_Controller.presentLoading()
				
				self?.list?.updateInspirations { [weak self] error in
					
					alertController.close { [weak self] in
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
						}
						else {
							
							LY_AlertView.present(title: String(key: "consumable.alert.add.success.alert"), preset: .done)
							self?.list = self?.list
						}
					}
				}
			}
		}
		UI.MainController.present(viewController, animated: true)
	}
	
	private func ocr() {
		
		let viewController:LY_OCR_ViewController = .init()
		viewController.handler = { [weak self] consumables in
			
			if !(consumables?.isEmpty ?? true) {
				
				consumables?.forEach({ consumable in
					
					if let existingConsumable = self?.list?.consumables.first(where: { $0 == consumable }) {
						
						existingConsumable.quantity = (existingConsumable.quantity ?? 0) + (consumable.quantity ?? 0)
					}
					else {
						
						self?.list?.consumables.append(consumable)
					}
				})
				
				let alertController = LY_Alert_Controller.presentLoading()
				
				self?.list?.updateInspirations { [weak self] error in
					
					alertController.close { [weak self] in
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
						}
						else {
							
							LY_AlertView.present(title: String(key: "consumable.alert.add.success.alert"), preset: .done)
							self?.list = self?.list
						}
					}
				}
			}
		}
		UI.MainController.present(viewController, animated: true)
	}
	
	private func updateEditButtons() {
		
		selectAllButton.title = String(key: "list.edit.selectAll.button")
		
		if list?.consumables.count ?? 0 != 0 {
			
			selectAllButton.isEnabled = true
			selectAllButton.title = String(key: "list.edit.selectAll.button") + " (\(list?.consumables.count ?? 0))"
			selectAllButton.action = { [weak self] _ in
				
				self?.selectAll(true)
			}
		}
		
		deleteButton.isEnabled = false
		
		if tableView.indexPathsForSelectedRows?.count ?? 0 != 0 {
			
			selectAllButton.isEnabled = true
			selectAllButton.title = String(key: "list.edit.selectNone.button") + " (\(tableView.indexPathsForSelectedRows?.count ?? 0))"
			selectAllButton.action = { [weak self] _ in
				
				self?.selectAll(false)
			}
			
			deleteButton.isEnabled = true
		}
	}
	
	private func selectAll(_ state:Bool) {
		
		tableView.allIndexPaths.forEach({
			
			if state {
				
				tableView.selectRow(at: $0, animated: true, scrollPosition: .none)
			}
			else {
				
				tableView.deselectRow(at: $0, animated: true)
			}
		})
		
		updateEditButtons()
	}
	
	private func delete() {
		
		if let indexPaths = tableView.indexPathsForSelectedRows, !indexPaths.isEmpty {
			
			let indexes:[Int] = indexPaths.compactMap({ indexPath in
				
				if let consumable = list?.consumables.filter({ $0.status?.rawValue ?? 0 == indexPath.section })[indexPath.row] {
					
					return list?.consumables.firstIndex(of: consumable)
				}
				
				return nil
			})
			
			if indexPaths.count == indexes.count {
				
				let alertController:LY_Alert_Controller = .init()
				alertController.title = String(key: "alert.error.title")
				alertController.add(String(key: "consumable.alert.delete.label"))
				
				let button = alertController.addButton(title: String(key: "consumable.alert.delete.button")) { [weak self] button in
					
					alertController.close { [weak self] in
						
						self?.list?.consumables.remove(atOffsets: .init(indexes))
						
						self?.updateEditButtons()
						
						self?.list?.updateInspirations({ [weak self] error in
							
							if let error = error {
								
								LY_Alert_Controller.present(error)
							}
							else {
								
								LY_AlertView.present(title: String(key: "consumable.delete.success.alert"), preset: .done)
								self?.list = self?.list
							}
						})
					}
				}
				button.isDelete = true
				alertController.addCancelButton()
				alertController.present()
			}
		}
	}
	
	private func updateBannerView() {
		
		UIView.animate {
			
			self.bannerView?.isHidden = !LY_Ads.shared.shouldDisplayAd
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
		
		if let cell = super.tableView(tableView, cellForRowAt: indexPath) as? LY_List_Inspiration_Consumable_TableViewCell {
			
			cell.consumable = list?.consumables.filter({ $0.status?.rawValue ?? 0 == indexPath.section })[indexPath.row]
			cell.copyHandler = { [weak self] consumable in
				
				consumable?.copy(source: self?.list)
			}
			
			if LY_User.current?.isAdmin ?? false {
				
				cell.renameHandler = { [weak self] consumable in
					
					consumable?.rename(source: self?.list, { [weak self] closure in
						
						self?.list?.updateInspirations(closure)
					})
				}
				
				cell.deleteHandler = { [weak self] consumable in
					
					consumable?.delete(source: self?.list, { [weak self] closure in
						
						self?.list?.updateInspirations(closure)
					})
				}
				
				cell.quantityHandler = { [weak self] consumable in
					
					self?.list?.updateInspirations({ error in
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
						}
					})
				}
			}
			
			return cell
		}
		
		return super.tableView(tableView, cellForRowAt: indexPath)
	}
	
	public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		
		if isEditing && LY_User.current?.isAdmin ?? false {
			
			updateEditButtons()
		}
	}
	
	public func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
		
		if isEditing && LY_User.current?.isAdmin ?? false {
			
			updateEditButtons()
		}
	}
	
	public func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
		
		return UIContextMenuConfiguration.init(identifier: indexPath as NSIndexPath, previewProvider: { () -> UIViewController? in
			
			return nil
			
		}) { (suggestedActions) -> UIMenu? in
			
			let cell = tableView.cellForRow(at: indexPath) as? LY_List_Inspiration_Consumable_TableViewCell
			return cell?.menu
		}
	}
	
	public func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		
		let cell = tableView.cellForRow(at: indexPath) as? LY_List_Inspiration_Consumable_TableViewCell
		return cell?.trailingSwipeActionsConfiguration
	}
	
	public func tableView(_ tableView: UITableView, targetIndexPathForMoveFromRowAt sourceIndexPath: IndexPath, toProposedIndexPath proposedDestinationIndexPath: IndexPath) -> IndexPath {
		
		return sourceIndexPath.section == proposedDestinationIndexPath.section ? proposedDestinationIndexPath : sourceIndexPath
	}
	
	public func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
		
		return LY_User.current?.isAdmin ?? false
	}
	
	public func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
		
		if let consumable = list?.consumables[sourceIndexPath.row] {
			
			list?.consumables.remove(at: sourceIndexPath.row)
			list?.consumables.insert(consumable, at: destinationIndexPath.row)
			
			for i in 0..<(list?.consumables.count ?? 0) {
				
				list?.consumables[i].order = i
			}
			
			list?.updateInspirations()
		}
	}
}

extension LY_Lists_Inspirations_Detail_ViewController : UITableViewDragDelegate {
	
	public func tableView(_ tableView: UITableView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
		
		let dragItem = UIDragItem(itemProvider: NSItemProvider())
		dragItem.localObject = list?.consumables[indexPath.row]
		return [dragItem]
	}
	
	public func tableView(_ tableView: UITableView, performDropWith coordinator: UITableViewDropCoordinator) {
		
		if let sourceIndexPath = coordinator.items.first?.sourceIndexPath, let destinationIndexPath = coordinator.destinationIndexPath {
			
			if let consumable = list?.consumables[sourceIndexPath.row] {
				
				list?.consumables.remove(at: sourceIndexPath.row)
				list?.consumables.insert(consumable, at: destinationIndexPath.row)
				
				for i in 0..<(list?.consumables.count ?? 0) {
					
					list?.consumables[i].order = i
				}
				
				list?.updateInspirations()
			}
		}
	}
}

extension LY_Lists_Inspirations_Detail_ViewController : UITableViewDropDelegate {
	
}
