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
			
			navigationItem.rightBarButtonItems = [editButtonItem, .init(customView: shareStackView)].compactMap({ $0 })
			
			var menuChildren = list?.menu.children ?? []
			
			if !(list?.consumables.isEmpty ?? true) {
				
				menuChildren.insert(UIAction(title: String(key: "list.settings.edit"), image: UIImage(systemName: "list.bullet.indent"), handler: { [weak self] _ in
					
					self?.setEditing(!(self?.isEditing ?? true), animated: true)
					
				}), at: 0)
			}
			
			editButton.menu = UIMenu(children: menuChildren)
			
			placeholderView.isHidden = true
			stackView.isHidden = false
			
			tableView.dismissPlaceholder()
			
			if list?.consumables.isEmpty ?? true {
				
				let placeholderView = tableView.showPlaceholder()
				placeholderView.title = nil
				placeholderView.image = UIImage(named: "placeholder_empty")
				
				if list?.isLocked ?? false {
					
					placeholderView.addLabel(String(key: "list.placeholder.label.locked"))
				}
				else {
					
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
				}
			}
			
			buttonsStackView.isHidden = list?.isLocked ?? false || list?.consumables.isEmpty ?? true
			
			if listener == nil {
				
				listener = list?.listenCustom() { [weak self] list, change in
					
					if change == .modified && !(self?.isEditing ?? true) {
						
						self?.list = list
					}
					else if change == .removed {
						
						if !(list?.isOwner ?? false) {
							
							let alertController = LY_Alert_Controller.present(LY_Error(String(key: "list.share.delete.alert")))
							alertController.dismissHandler = { [weak self] in
								
								self?.navigationController?.popViewController(animated: true)
							}
						}
						else {
							
							self?.navigationController?.popViewController(animated: true)
						}
					}
				}
			}
			
			tableView.headerView = nil
			
			if let nextScheduleDate = list?.scheduleDates?.filter({ $0.end ?? Date() > Date() }).sorted(by: { $0.start ?? Date() < $1.start ?? Date() }).first?.start {
				
				let iconImageView:LY_ImageView = .init(image: UIImage(systemName: "calendar"))
				iconImageView.tintColor = Colors.Primary
				iconImageView.snp.makeConstraints { make in
					make.size.equalTo(1.5*UI.Margins)
				}
				
				let titleLabel:LY_Label = .init([String(key: "list.programmed.title"),RelativeDateTimeFormatter().string(for: nextScheduleDate)].compactMap({ $0 }).joined(separator: " "))
				titleLabel.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
				
				let arrowImageView:LY_ImageView = .init(image: UIImage(systemName: "chevron.right.circle.fill"))
				arrowImageView.tintColor = Colors.Content.Text.withAlphaComponent(0.5)
				arrowImageView.snp.makeConstraints { make in
					make.size.equalTo(1.5*UI.Margins)
				}
				
				let stackView:UIStackView = .init(arrangedSubviews: [iconImageView,titleLabel,arrowImageView])
				stackView.axis = .horizontal
				stackView.spacing = UI.Margins
				stackView.alignment = .center
				stackView.isLayoutMarginsRelativeArrangement = true
				stackView.layoutMargins = .init(horizontal: UI.Margins, vertical: 3*UI.Margins/4)
				stackView.backgroundColor = Colors.Content.Text.withAlphaComponent(0.05)
				stackView.layer.cornerRadius = UI.CornerRadius/3
				stackView.addGestureRecognizer(UITapGestureRecognizer(block: { _ in
					
					LY_TabBarController.select(.Menu)
					(((UI.MainController.tabBarController as? LY_TabBarController)?.selectedViewController as? LY_NavigationController)?.viewControllers.first as? LY_Menu_ViewController)?.selectedDate = nextScheduleDate
				}))
				
				let view:UIView = .init()
				view.addSubview(stackView)
				stackView.snp.makeConstraints { make in
					make.edges.equalToSuperview().inset(UI.Margins)
				}
				tableView.headerView = view
			}
			
			getIdea()
			
			personsStackView.isEditing = true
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
	private var ideaButtonTimer:Timer?
	private lazy var ideaButton:LY_Button = {
		
		$0.isHidden = true
		$0.isPrimary = false
		$0.image = UIImage(systemName: "lightbulb.fill")
		let size = 4*UI.Margins
		$0.configuration?.background.cornerRadius = size/2
		$0.snp.makeConstraints { make in
			
			make.size.equalTo(size)
		}
		
		ideaButtonTimer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true, block: { [weak self] _ in
			
			self?.ideaButton.pulse(Colors.Secondary)
			self?.ideaButton.jiggle()
		})
		
		return $0
		
	}(LY_Button())
	
	deinit {
		
		listener?.remove()
		ideaButtonTimer?.invalidate()
		ideaButtonTimer = nil
	}
	
	public override func loadView() {
		
		super.loadView()
		
		tableView.allowsMultipleSelectionDuringEditing = true
		tableView.dragInteractionEnabled = true
		tableView.dragDelegate = self
		tableView.dropDelegate = self
		tableView.register(LY_List_Custom_Consumable_TableViewCell.self, forCellReuseIdentifier: LY_List_Custom_Consumable_TableViewCell.identifier)
		
		view.addSubview(ideaButton)
		ideaButton.snp.makeConstraints { make in
			make.right.bottom.equalTo(tableView).inset(UI.Margins)
		}
		
		descriptionView.addGestureRecognizer(UITapGestureRecognizer(block: { [weak self] _ in
			
			let viewController:LY_Lists_Custom_Detail_Description_ViewController = .init()
			viewController.list = self?.list
			UI.MainController.present(LY_NavigationController(rootViewController: viewController), animated: true)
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
		
		personsStackView.stepper.addAction(.init(handler: { [weak self] _ in
			
			self?.personsStackView.stepper.showLoadingIndicatorView()
			
			self?.list?.persons = Int(self?.personsStackView.stepper.value ?? 0.0)
			self?.list?.updateCustom { error in
				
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
			
			self.buttonsStackView.isHidden = editing || self.list?.isLocked ?? false || self.list?.consumables.isEmpty ?? true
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
			
			tagsView.isHidden = consumables?.isEmpty ?? true
			tagsView.reset()
			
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
	
	private func getIdea() {
		
		ideaButton.isHidden = true
		
		LY_List.getAllInspirations { [weak self] lists, error in
			
			var maxCommonCount = 0
			var listWithMostCommonConsumables:LY_List?
			
			lists?.forEach({ list in
				
				if let listConsumables = self?.list?.consumables {
					
					let commonElements = listConsumables.filter { list.consumables.contains($0) }
					
					if commonElements.count > maxCommonCount {
						
						maxCommonCount = commonElements.count
						listWithMostCommonConsumables = list
					}
				}
			})
			
			if let consumables = listWithMostCommonConsumables?.consumables.filter({ !(self?.list?.consumables.contains($0) ?? false) }), !consumables.isEmpty, consumables.count <= 5 {
				
				self?.ideaButton.isHidden = false
				self?.ideaButton.action = { [weak self] button in
					
					let alertController:LY_Alert_Controller = .init()
					alertController.title = String(key: "list.idea.alert.title")
					alertController.add(String(key: "list.idea.alert.content"))
					let label = alertController.add(listWithMostCommonConsumables?.fullName)
					label.font = Fonts.Content.Title.H4
					
					let tagsView:LY_TagsView = .init()
					tagsView.isCentered = true
					consumables.forEach({
						
						tagsView.add($0.fullName)
					})
					
					alertController.add(tagsView)
					
					alertController.addButton(title: String(key: "list.idea.alert.button.add")) { [weak self] button in
						
						button?.isLoading = true
						
						self?.list?.consumables.append(contentsOf: consumables)
						self?.list?.updateCustom { error in
							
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
					
					let button = alertController.addButton(title: String(key: "list.idea.alert.button.see")) { _ in
						
						let viewController:LY_Lists_Inspirations_Detail_ViewController = .init()
						viewController.list = listWithMostCommonConsumables
						
						UI.MainController.present(LY_NavigationController(rootViewController: viewController), animated: true)
					}
					button.isPrimary = false
					button.style = .tinted
					alertController.addCancelButton()
					alertController.present(as: .Sheet)
				}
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
			(section == 1 && list?.consumables.checked?.isEmpty ?? true) ||
			list?.consumables.isEmpty ?? true {
			
			return nil
		}
		
		let view:LY_TableViewHeaderView = .init(reuseIdentifier: LY_TableViewHeaderView.identifier)
		view.label.text = LY_List.Consumable.Status.allCases[section].name
		return view
	}
	
	public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
		
		if (section == 0 && list?.consumables.unchecked?.isEmpty ?? true && list?.isLocked ?? false) ||
			(section == 1 && list?.consumables.checked?.isEmpty ?? true) ||
			list?.consumables.isEmpty ?? true {
			
			return 0.0
		}
		
		return UITableView.automaticDimension
	}
	
	public func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
		
		if section == 0 && !(list?.consumables.isEmpty ?? true) && list?.consumables.unchecked?.isEmpty ?? true && !(list?.isLocked ?? false) {
			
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
		
		if section == 0 && (list?.consumables.isEmpty ?? true) && list?.consumables.unchecked?.isEmpty ?? true && !(list?.isLocked ?? false) {
			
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
				
				consumable?.rename(source: self?.list, { [weak self] closure in
					
					self?.list?.updateCustom(closure)
				})
			}
			
			cell.moveHandler = { [weak self] consumable in
				
				consumable?.move(source: self?.list)
			}
			
			cell.copyHandler = { [weak self] consumable in
				
				consumable?.copy(source: self?.list)
			}
			
			cell.deleteHandler = { [weak self] consumable in
				
				consumable?.delete(source: self?.list, { [weak self] closure in
					
					self?.list?.updateCustom { [weak self] error in
						
						closure?(error)
						
						if error == nil {
							
							if self?.list?.consumables.unchecked?.isEmpty ?? false && !(self?.list?.consumables.checked?.isEmpty ?? true) {
								
								self?.success()
							}
						}
					}
				})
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
