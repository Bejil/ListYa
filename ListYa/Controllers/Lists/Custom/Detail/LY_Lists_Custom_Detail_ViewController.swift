//
//  LY_Lists_Custom_Detail_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 20/03/2023.
//

import Foundation
import UIKit
import SPConfetti
import FirebaseFirestore

public class LY_Lists_Custom_Detail_ViewController : LY_Lists_Detail_ViewController {
	
	public override var list: LY_List? {
		
		didSet {
			
			if isEditing {
				
				isEditing = false
			}
			
			shareStackView.list = list
			
			let state = !(list?.consumables.isEmpty ?? true)
			navigationItem.rightBarButtonItems = [state ? editButtonItem : nil, .init(customView: shareStackView)].compactMap({ $0 })
			
			var children = [
				
				UIAction(title: String(key: "list.settings.edit"), image: UIImage(systemName: "list.bullet.indent"), handler: { [weak self] _ in
					
					self?.setEditing(!(self?.isEditing ?? true), animated: true)
				}),
				UIAction(title: String(key: list?.isLocked ?? false ? "list.settings.lock.off" : "list.settings.lock.on"), image: UIImage(systemName: list?.isLocked ?? false ? "lock.open" : "lock"), handler: { [weak self] _ in
					
					self?.list?.isLocked = !(self?.list?.isLocked ?? false)
					self?.list?.updateCustom() { [weak self] error in
						
						if let error = error {
							
							self?.list?.isLocked = !(self?.list?.isLocked ?? false)
							LY_Alert_Controller.present(error)
						}
						else {
							
							LY_AlertView.present(title: String(key: self?.list?.isLocked ?? false ? "list.settings.lock.on.success" : "list.settings.lock.off.success"), preset: .custom(UIImage(systemName: self?.list?.isLocked ?? false ? "lock.open" : "lock")!))
						}
					}
				}),
				UIAction(title: String(key: list?.isPinned ?? false ? "list.pin.off.action" : "list.pin.on.action"), image: UIImage(systemName: list?.isPinned ?? false ? "pin.slash" : "pin"), handler: { [weak self] _ in
					
					self?.list?.isPinned = !(self?.list?.isPinned ?? false)
					self?.list?.updateCustom({ [weak self] error in
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
							self?.list?.isPinned = !(self?.list?.isPinned ?? false)
						}
						else {
							
							LY_AlertView.present(title: String(key: self?.list?.isPinned ?? false ? "list.pin.on.succes" : "list.pin.off.succes"), preset: .custom(UIImage(systemName: self?.list?.isPinned ?? false ? "pin" : "pin.slash")!))
						}
					})
				})
			]
			
			if list?.isOwner ?? false {
				
				children.append(UIAction(title: String(key: "list.share.action"), image: UIImage(systemName: "paperplane"), handler: { [weak self] _ in
					
					LY_Ads.shared.presentRewardedInterstitial(LY_Ads.Identifiers.FullScreen.CustomShare) { [weak self] in
						
						let alertController:LY_List_Custom_Share_AlertController = .init()
						alertController.list = self?.list
						alertController.present()
					}
				}))
			}
			
			children.append(UIAction(title: String(key: "list.export.action"), image: UIImage(systemName: "square.and.arrow.up"), handler: { [weak self] _ in
				
				self?.export()
			}))
			
			if LY_User.current?.isAdmin ?? false {
				
				children.append(UIAction(title: String(key: "list.publish.action"), image: UIImage(systemName: "icloud.and.arrow.up"), handler: { [weak self] _ in
					
					let alertController:LY_Alert_Controller = .init()
					alertController.title = String(key: "list.publish.alert.title")
					alertController.add(String(key: "list.publish.alert.content.0"))
					alertController.add(String(key: "list.publish.alert.content.1"))
					alertController.add(String(key: "list.publish.alert.content.2"))
					
					let tagTextField:LY_TextField = .init()
					tagTextField.placeholder = String(key: "list.publish.alert.tag")
					tagTextField.type = .select
					tagTextField.selectButton?.showsMenuAsPrimaryAction = true
					tagTextField.selectButton?.menu = .init(children: LY_List.Tag.Style.allCases.filter({ $0 != .Custom }).compactMap({ style in
						
						UIAction(title: style.name, handler: { [weak self] _ in
							
							self?.list?.tag = .init()
							self?.list?.tag?.style = style
							tagTextField.text = style.name
						})
					}))
					alertController.add(tagTextField)
					
					let dietTextField:LY_TextField = .init()
					dietTextField.placeholder = String(key: "list.publish.alert.diet")
					dietTextField.type = .select
					dietTextField.selectButton?.showsMenuAsPrimaryAction = true
					dietTextField.selectButton?.menu = .init(children: LY_List.Diet.allCases.compactMap({ diet in
						
						UIAction(title: diet.name, handler: { [weak self] _ in
							
							self?.list?.diet = diet
							dietTextField.text = diet.name
						})
					}))
					alertController.add(dietTextField)
					
					alertController.addButton(title: String(key: "list.publish.alert.button")) { [weak self] button in
						
						button?.isLoading = true
						
						self?.list?.saveInspirations({ error in
							
							button?.isLoading = false
							
							alertController.close {
								
								if let error = error {
									
									LY_Alert_Controller.present(error)
								}
								else {
									
									LY_AlertView.present(title: String(key: "list.publish.alert.success"), preset: .done)
								}
							}
						})
					}
					alertController.addCancelButton()
					alertController.present()
				}))
			}
			
			editButton.menu = .init(children: children)
			
			buttonsStackView.isHidden = list?.isLocked ?? false
			
			if listener == nil {
				
				listener = list?.listen() { [weak self] list, change in
					
					if change == .modified && !(self?.isEditing ?? true) {
						
						self?.list = list
					}
					else if change == .removed {
						
						let alertController = LY_Alert_Controller.present(LY_Error(String(key: "list.share.delete.alert")))
						alertController.dismissHandler = { [weak self] in
							
							self?.navigationController?.popViewController(animated: true)
						}
					}
				}
			}
		}
	}
	private var listener:ListenerRegistration?
	private lazy var editButton:LY_Button = {
		
		$0.style = .transparent
		$0.snp.removeConstraints()
		$0.showTouchEffect = false
		$0.image = UIImage(systemName: "slider.horizontal.3")?.applyingSymbolConfiguration(.init(scale: .medium))
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins/2, vertical: UI.Margins/3)
		$0.showsMenuAsPrimaryAction = true
		return $0
		
	}(LY_Button())
	public override var editButtonItem: UIBarButtonItem {
		
		return .init(customView: editButton)
	}
	private lazy var shareStackView:LY_List_Custom_Share_StackView = .init()
	private lazy var selectAllButton:LY_Button = {
		
		$0.style = .tinted
		$0.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-3)
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins, vertical: UI.Margins/2)
		return $0
		
	}(LY_Button())
	private lazy var checkButton:LY_Button = {
		
		$0.isPrimary = false
		$0.image = UIImage(systemName: "checkmark.square.fill")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins/3)
		$0.setContentHuggingPriority(.defaultHigh, for: .horizontal)
		return $0
		
	}(LY_Button(){ [weak self] _ in
		
		self?.checkAll(true)
	})
	private lazy var uncheckButton:LY_Button = {
		
		$0.isPrimary = false
		$0.image = UIImage(systemName: "square")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins/3)
		$0.setContentHuggingPriority(.defaultHigh, for: .horizontal)
		return $0
		
	}(LY_Button(){ [weak self] _ in
		
		self?.checkAll(false)
	})
	private lazy var copyButton:LY_Button = {
		
		$0.image = UIImage(systemName: "doc.on.doc")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins/3)
		$0.configuration?.baseBackgroundColor = Colors.Tertiary
		$0.setContentHuggingPriority(.defaultHigh, for: .horizontal)
		return $0
		
	}(LY_Button(){ [weak self] _ in
		
		self?.copy()
	})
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
		return $0
		
	}(UIStackView(arrangedSubviews: [selectAllButton,checkButton,uncheckButton,copyButton,deleteButton]))
	private lazy var bannerView = LY_Ads.shared.presentBanner(LY_Ads.Identifiers.Banner.CustomDetail, self)
	
	deinit {
		
		listener?.remove()
	}
	
	public override func loadView() {
		
		super.loadView()
		
		placeholderView.title = nil
		placeholderView.image = UIImage(named: "placeholder_empty")
		placeholderView.addLabel(String(key: "list.placeholder.label"))
		placeholderView.addButton(String(key: "list.placeholder.add.button")) { [weak self] _ in
			
			self?.addConsumable()
		}
		
		let placeholderSpeechButton:LY_Button = .init(String(key: "list.placeholder.speech.button")) { [weak self] _ in
			
			self?.speech()
		}
		placeholderSpeechButton.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
		placeholderSpeechButton.image = UIImage(systemName: "mic")
		placeholderSpeechButton.style = .tinted
		
		let placeholderOcrButton:LY_Button = .init(String(key: "list.placeholder.ocr.button")) { [weak self] _ in
			
			self?.ocr()
		}
		placeholderOcrButton.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
		placeholderOcrButton.image = UIImage(systemName: "doc.viewfinder")
		placeholderOcrButton.style = .tinted
		
		let placeholderButtonsStackView:UIStackView = .init(arrangedSubviews: [placeholderSpeechButton,placeholderOcrButton])
		placeholderButtonsStackView.axis = .horizontal
		placeholderButtonsStackView.spacing = UI.Margins
		placeholderButtonsStackView.alignment = .center
		placeholderButtonsStackView.distribution = .fillEqually
		placeholderView.contentStackView.addArrangedSubview(placeholderButtonsStackView)
		
		tableView.allowsMultipleSelectionDuringEditing = true
		tableView.dragInteractionEnabled = true
		tableView.dragDelegate = self
		tableView.dropDelegate = self
		tableView.register(LY_List_Custom_Consumable_TableViewCell.self, forCellReuseIdentifier: LY_List_Custom_Consumable_TableViewCell.identifier)
		
		descriptionView.addGestureRecognizer(UITapGestureRecognizer(block: { [weak self] _ in
			
			if self?.list?.isLocked ?? false {
				
				let viewController:LY_Lists_Inspirations_Detail_Description_ViewController = .init()
				viewController.list = self?.list
				UI.MainController.present(LY_NavigationController(rootViewController: viewController), animated: true)
			}
			else {
				
				let viewController:LY_Lists_Custom_Detail_Description_ViewController = .init()
				viewController.list = self?.list
				viewController.updateHandler = { [weak self] in
					
					self?.descriptionLabel.attributedText = self?.list?.description?.rtfAttributedString
				}
				UI.MainController.present(LY_NavigationController(rootViewController: viewController), animated: true)
			}
		}))
		
		let speechButton:LY_Button = .init() { [weak self] _ in
			
			self?.speech()
		}
		speechButton.isPrimary = false
		speechButton.image = UIImage(systemName: "mic")
		speechButton.style = .transparent
		speechButton.configuration?.baseForegroundColor =  Colors.Content.Text.withAlphaComponent(0.5)
		
		let speechView:UIView = .init()
		speechView.addSubview(speechButton)
		speechButton.snp.makeConstraints { make in
			make.top.bottom.centerX.equalToSuperview()
		}
		buttonsStackView.addArrangedSubview(speechView)
		
		let addButton:LY_Button = .init() { [weak self] _ in
			
			self?.addConsumable()
		}
		addButton.image = UIImage(systemName: "plus")
		
		let addView:UIView = .init()
		addView.addSubview(addButton)
		addButton.snp.makeConstraints { make in
			make.top.bottom.centerX.equalToSuperview()
		}
		buttonsStackView.addArrangedSubview(addView)
		
		let ocrButton:LY_Button = .init() { [weak self] _ in
			
			self?.ocr()
		}
		ocrButton.isPrimary = false
		ocrButton.image = UIImage(systemName: "doc.viewfinder")
		ocrButton.style = .transparent
		ocrButton.configuration?.baseForegroundColor =  Colors.Content.Text.withAlphaComponent(0.5)
		
		let ocrView:UIView = .init()
		ocrView.addSubview(ocrButton)
		ocrButton.snp.makeConstraints { make in
			make.top.bottom.centerX.equalToSuperview()
		}
		buttonsStackView.addArrangedSubview(ocrView)
		
		stackView.addArrangedSubview(editStackView)
		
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
	
	public override func viewWillDisappear(_ animated: Bool) {
		
		super.viewWillDisappear(animated)
		
		list?.scheduleLastConsultation()
	}
	
	private func updateBannerView() {
		
		UIView.animate {
			
			self.bannerView?.isHidden = !LY_Ads.shared.shouldDisplayAd
			self.bannerView?.alpha = self.bannerView?.isHidden ?? false ? 0.0 : 1.0
			self.bannerView?.superview?.layoutIfNeeded()
		}
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		tableView.setEditing(editing, animated: true)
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
			
			consumables?.prefix(10).forEach({ consumable in
				
				if let name = consumable.name {
					
					let tag:LY_Tag = .init()
					tag.text = name
					tag.customData = consumable
					tag.actionHandler = { _ in
						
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
				
				if let userConsumable = LY_User.current?.consumables.first(where: { $0 == consumable }) {
					
					userConsumable.usageCount = (userConsumable.usageCount ?? 0) + 1
					userConsumable.modificationDate = .init()
				}
				else {
					
					let userConsumable:LY_List.Consumable = .init()
					userConsumable.name = consumable.name
					userConsumable.usageCount = 1
					userConsumable.modificationDate = .init()
					LY_User.current?.consumables.append(userConsumable)
				}
				
				LY_User.current?.update(nil)
				
				textField?.text = nil
				mostUsedClosure()
				
				quantityStepper.consumable = .init()
				
				if self?.list?.consumables.contains(consumable) ?? false {
					
					LY_AlertView.present(title: String(key: "consumable.alert.add.already.alert"), preset: .custom(UIImage(systemName: "exclamationmark.triangle")!))
				}
				else {
					
					self?.list?.consumables.append(consumable)
					self?.list?.updateCustom({ [weak self] error in
						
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
				
				self?.list?.updateCustom { [weak self] error in
					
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
				
				self?.list?.updateCustom { [weak self] error in
					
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
	
	private func success() {
		
		let viewController:LY_Alert_Controller = .init()
		viewController.title = String(key: "list.alert.fill.alert.title")
		let label = viewController.add(String(key: "list.alert.fill.alert.emoji"))
		label.font = Fonts.Content.Text.Regular.withSize(Fonts.Size*10)
		viewController.add(String(key: "list.alert.fill.alert.content"))
		viewController.addDismissButton()
		viewController.dismissHandler = {
			
			SPConfetti.stopAnimating()
		}
		viewController.present {
			
			SPConfettiConfiguration.particlesConfig.birthRate = 30
			SPConfettiConfiguration.particlesConfig.colors = [Colors.Primary,Colors.Secondary,Colors.Tertiary]
			SPConfetti.startAnimating(.fullWidthToDown, particles: [.arc])
		}
		
		LY_Ads.shared.presentInterstitial(LY_Ads.Identifiers.FullScreen.CustomSuccess)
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
		
		checkButton.isEnabled = false
		uncheckButton.isEnabled = false
		copyButton.isEnabled = false
		deleteButton.isEnabled = false
		
		if tableView.indexPathsForSelectedRows?.count ?? 0 != 0 {
			
			selectAllButton.isEnabled = true
			selectAllButton.title = String(key: "list.edit.selectNone.button") + " (\(tableView.indexPathsForSelectedRows?.count ?? 0))"
			selectAllButton.action = { [weak self] _ in
				
				self?.selectAll(false)
			}
			
			let consumables = (tableView.indexPathsForSelectedRows ?? []).compactMap({ (tableView.cellForRow(at:$0) as? LY_List_Custom_Consumable_TableViewCell)?.consumable })
			checkButton.isEnabled = !consumables.allSatisfy({ $0.status ?? .Unchecked == .Checked })
			uncheckButton.isEnabled = !consumables.allSatisfy({ $0.status ?? .Unchecked == .Unchecked })
			copyButton.isEnabled = true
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
	
	private func checkAll(_ state:Bool) {
		
		if let indexPaths = tableView.indexPathsForSelectedRows, !indexPaths.isEmpty {
			
			list?.consumables.forEach({
				
				$0.status = state ? .Checked : .Unchecked
			})
			
			if state {
				
				checkButton.isLoading = true
			}
			else {
				
				uncheckButton.isLoading = true
			}
			
			list?.updateCustom({ [weak self] error in
				
				if state {
					
					self?.checkButton.isLoading = false
				}
				else {
					
					self?.uncheckButton.isLoading = true
				}
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					self?.list = self?.list
					
					if self?.list?.consumables.allSatisfy({ $0.status == .Checked }) ?? false {
						
						self?.success()
					}
					else {
						
						LY_AlertView.present(title: String(key: "consumable.update.success.alert"), preset: .done)
					}
				}
			})
		}
	}
	
	private func copy() {
		
		if let indexPaths = tableView.indexPathsForSelectedRows, !indexPaths.isEmpty {
			
			let consumables:[LY_List.Consumable] = indexPaths.compactMap({ indexPath in
				
				list?.consumables.filter({ $0.status?.rawValue ?? 0 == indexPath.section })[indexPath.row]
			})
			
			copyButton.isLoading = true
			
			LY_List.getAllCustom { [weak self] lists, error in
				
				self?.copyButton.isLoading = false
				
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
								
								consumables.compactMap({ $0 }).forEach({ consumable in
									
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
						
						self?.list?.updateCustom({ [weak self] error in
							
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
}

extension LY_Lists_Custom_Detail_ViewController {
	
	public func numberOfSections(in tableView: UITableView) -> Int {
		
		return LY_List.Consumable.Status.allCases.count
	}
	
	public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
		
		if (section == 0 && list?.consumables.unchecked?.isEmpty ?? true && list?.isLocked ?? false) ||
			(section == 1 && list?.consumables.checked?.isEmpty ?? true) {
			
			return nil
		}
		
		let view:LY_TableViewHeaderView = .init(reuseIdentifier: LY_TableViewHeaderView.identifier)
		view.label.text = LY_List.Consumable.Status.allCases[section].name
		return view
	}
	
	public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
		
		if (section == 0 && list?.consumables.unchecked?.isEmpty ?? true && list?.isLocked ?? false) ||
			(section == 1 && list?.consumables.checked?.isEmpty ?? true) {
			
			return 0.0
		}
		
		return UITableView.automaticDimension
	}
	
	public func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
		
		if section == 0 && list?.consumables.unchecked?.isEmpty ?? true && !(list?.isLocked ?? false) {
			
			let view:LY_List_Custom_Consumable_TableViewFooterView = .init(reuseIdentifier: LY_List_Custom_Consumable_TableViewFooterView.identifier)
			view.handler = { [weak self] in
				
				self?.addConsumable()
			}
			return view
		}
		else {
			
			return nil
		}
	}
	
	public func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
		
		if section == 0 && list?.consumables.unchecked?.isEmpty ?? true && !(list?.isLocked ?? false) {
			
			return UITableView.automaticDimension
		}
		
		return 0.0
	}
	
	public override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		
		if section == 0 {
			
			return list?.consumables.unchecked?.count ?? 0
		}
		else if section == 1 {
			
			return list?.consumables.checked?.count ?? 0
		}
		
		return 0
	}
	
	public override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		if let cell = super.tableView(tableView, cellForRowAt: indexPath) as? LY_List_Custom_Consumable_TableViewCell {
			
			cell.list = list
			
			if indexPath.section == 0 {
				
				cell.consumable = list?.consumables.unchecked?.sorted(by: { $0.order ?? 0 < $1.order ?? 0 })[indexPath.row]
			}
			else if indexPath.section == 1 {
				
				cell.consumable = list?.consumables.checked?.sorted(by: { $0.order ?? 0 < $1.order ?? 0 })[indexPath.row]
			}
			
			cell.renameHandler = { [weak self] consumable in
				
				let alertController:LY_Alert_Controller = .init()
				alertController.title = String(key: "consumable.alert.rename.title")
				
				let textField:LY_TextField = .init()
				textField.placeholder = String(key: "consumable.alert.rename.textField.placeholder")
				textField.text = consumable?.name
				textField.isMandatory = true
				alertController.add(textField)
				
				let tagsView:LY_TagsView = .init()
				tagsView.isHidden = true
				
				let fillTagsView:(([LY_List.Consumable]?)->Void) = { consumables in
					
					tagsView.reset()
					
					consumables?.prefix(10).forEach({ consumable in
						
						if let name = consumable.name {
							
							let tag:LY_Tag = .init()
							tag.text = name
							tag.customData = consumable
							tag.actionHandler = { _ in
								
								textField.text = consumable.name
							}
							tagsView.add(tag)
						}
					})
				}
				
				let mostUsedClosure:(()->Void) = { [weak self] in
					
					fillTagsView(LY_List.Consumable.mostUsed?.filter({ !(self?.list?.consumables.contains($0) ?? false) }))
				}
				
				alertController.add(tagsView)
				mostUsedClosure()
				
				let button = alertController.addButton(title: String(key: "consumable.alert.rename.button")) { [weak self] button in
					
					consumable?.name = textField.text
					
					self?.list?.updateCustom({ [weak self] error in
						
						button?.isLoading = false
						
						alertController.close() { [weak self] in
							
							if let error = error {
								
								LY_Alert_Controller.present(error)
							}
							else {
								
								LY_AlertView.present(title: String(key: "consumable.alert.rename.success.alert"), preset: .done)
								self?.tableView.reloadRows(at: [indexPath], with: .automatic)
							}
						}
					})
				}
				
				textField.changeHandler = { [weak self] textField in
					
					button.isEnabled = !(textField?.text?.isEmpty ?? true)
					
					let searchedConsumables = LY_User.current?.consumables.filter({ $0.name?.lowercased().contains(textField?.text?.lowercased() ?? "") ?? false && !(self?.list?.consumables.contains($0) ?? true) })
					if searchedConsumables?.isEmpty ?? true {
						
						mostUsedClosure()
					}
					else {
						
						fillTagsView(searchedConsumables)
					}
				}
				
				textField.returnHandler = { _ in
					
					if button.isEnabled {
						
						button.sendActions(for: .touchUpInside)
					}
				}
				
				alertController.addCancelButton()
				alertController.present {
					
					textField.becomeFirstResponder()
				}
			}
			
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
			}
			
			cell.deleteHandler = { [weak self] consumable in
				
				if let consumable = consumable, let index = self?.list?.consumables.firstIndex(of: consumable) {
					
					let alertController:LY_Alert_Controller = .init()
					alertController.title = consumable.name
					alertController.add(String(key: "consumable.alert.delete.label"))
					
					let button = alertController.addButton(title: String(key: "consumable.alert.delete.button")) { [weak self] button in
						
						button?.isLoading = true
						
						self?.list?.consumables.remove(at: index)
						
						self?.list?.updateCustom { [weak self] error in
							
							button?.isLoading = false
							
							alertController.close() { [weak self] in
								
								if let error = error {
									
									LY_Alert_Controller.present(error)
								}
								else {
									
									LY_AlertView.present(title: String(key: "consumable.alert.delete.success.alert"), preset: .done)
									
									self?.list = self?.list
									
									if self?.list?.consumables.unchecked?.isEmpty ?? false && !(self?.list?.consumables.checked?.isEmpty ?? true) {
										
										self?.success()
									}
								}
							}
						}
					}
					button.isDelete = true
					alertController.addCancelButton()
					alertController.present()
				}
			}
			
			cell.quantityHandler = { [weak self] consumable in
				
				self?.list?.updateCustom({ error in
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
				})
			}
			
			return cell
		}
		
		return super.tableView(tableView, cellForRowAt: indexPath)
	}
	
	public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		
		if !isEditing {
			
			var consumable:LY_List.Consumable?
			
			if indexPath.section == 0 {
				
				consumable = list?.consumables.unchecked?.sorted(by: { $0.order ?? 0 < $1.order ?? 0 })[indexPath.row]
			}
			else if indexPath.section == 1 {
				
				consumable = list?.consumables.checked?.sorted(by: { $0.order ?? 0 < $1.order ?? 0 })[indexPath.row]
			}
			
			let status = consumable?.status ?? .Unchecked
			consumable?.status = status == .Unchecked ? .Checked : .Unchecked
			list?.updateCustom({ [weak self] error in
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					UIApplication.feedBack(consumable?.status ?? .Unchecked == .Checked ? .On : .Off)
					self?.list = self?.list
					
					if self?.list?.consumables.unchecked?.isEmpty ?? false {
						
						self?.success()
					}
				}
			})
		}
		else {
			
			updateEditButtons()
		}
	}
	
	public func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
		
		if isEditing {
			
			updateEditButtons()
		}
	}
	
	public func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
		
		return UIContextMenuConfiguration.init(identifier: indexPath as NSIndexPath, previewProvider: { () -> UIViewController? in
			
			return nil
			
		}) { (suggestedActions) -> UIMenu? in
			
			let cell = tableView.cellForRow(at: indexPath) as? LY_List_Custom_Consumable_TableViewCell
			return cell?.menu
		}
	}
	
	public func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		
		let cell = tableView.cellForRow(at: indexPath) as? LY_List_Custom_Consumable_TableViewCell
		return cell?.trailingSwipeActionsConfiguration
	}
	
	public func tableView(_ tableView: UITableView, targetIndexPathForMoveFromRowAt sourceIndexPath: IndexPath, toProposedIndexPath proposedDestinationIndexPath: IndexPath) -> IndexPath {
		
		return sourceIndexPath.section == proposedDestinationIndexPath.section ? proposedDestinationIndexPath : sourceIndexPath
	}
	
	public func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
		
		return true
	}
	
	public func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
		
		var consumables:[LY_List.Consumable]?
		
		if sourceIndexPath.section == 0 {
			
			consumables = list?.consumables.unchecked?.sorted(by: { $0.order ?? 0 < $1.order ?? 0 })
		}
		else if sourceIndexPath.section == 1 {
			
			consumables = list?.consumables.checked?.sorted(by: { $0.order ?? 0 < $1.order ?? 0 })
		}
		
		if let consumable = consumables?[sourceIndexPath.row] {
			
			consumables?.remove(at: sourceIndexPath.row)
			consumables?.insert(consumable, at: destinationIndexPath.row)
			
			for i in 0..<(consumables?.count ?? 0) {
				
				consumables?[i].order = i
			}
			
			list?.updateCustom()
		}
	}
}

extension LY_Lists_Custom_Detail_ViewController : UITableViewDragDelegate {
	
	public func tableView(_ tableView: UITableView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
		
		var consumables:[LY_List.Consumable]?
		
		if indexPath.section == 0 {
			
			consumables = list?.consumables.unchecked?.sorted(by: { $0.order ?? 0 < $1.order ?? 0 })
		}
		else if indexPath.section == 1 {
			
			consumables = list?.consumables.checked?.sorted(by: { $0.order ?? 0 < $1.order ?? 0 })
		}
		
		let dragItem = UIDragItem(itemProvider: NSItemProvider())
		dragItem.localObject = consumables?[indexPath.row]
		return [dragItem]
	}
	
	public func tableView(_ tableView: UITableView, performDropWith coordinator: UITableViewDropCoordinator) {
		
		if let sourceIndexPath = coordinator.items.first?.sourceIndexPath, let destinationIndexPath = coordinator.destinationIndexPath {
			
			var consumables:[LY_List.Consumable]?
			
			if sourceIndexPath.section == 0 {
				
				consumables = list?.consumables.unchecked?.sorted(by: { $0.order ?? 0 < $1.order ?? 0 })
			}
			else if sourceIndexPath.section == 1 {
				
				consumables = list?.consumables.checked?.sorted(by: { $0.order ?? 0 < $1.order ?? 0 })
			}
			
			if let consumable = consumables?[sourceIndexPath.row] {
				
				consumables?.remove(at: sourceIndexPath.row)
				consumables?.insert(consumable, at: destinationIndexPath.row)
				
				for i in 0..<(consumables?.count ?? 0) {
					
					consumables?[i].order = i
				}
				
				list?.updateCustom()
			}
		}
	}
}

extension LY_Lists_Custom_Detail_ViewController : UITableViewDropDelegate {
	
}
