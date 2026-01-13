//
//  LY_List_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 02/11/2023.
//

import Foundation
import UIKit

extension LY_List {
	
	public var menu:UIMenu {
		
		var children = [
			
			UIAction(title: String(key: "list.settings.rename"), image: UIImage(systemName: "textformat"), handler: { [weak self] _ in
				
				self?.rename()
			}),
			UIAction(title: String(key: isLocked ?? false ? "list.settings.lock.off" : "list.settings.lock.on"), image: UIImage(systemName: isLocked ?? false ? "lock.open" : "lock"), handler: { [weak self] _ in
				
				self?.lock()
			}),
			UIAction(title: String(key: isPinned ?? false ? "list.pin.off.action" : "list.pin.on.action"), image: UIImage(systemName: isPinned ?? false ? "pin.slash" : "pin"), handler: { [weak self] _ in
				
				self?.pin()
			})
		]
		
		if isOwner ?? false {
			
			children.append(UIAction(title: String(key: "list.share.action"), image: UIImage(systemName: "paperplane"), handler: { [weak self] _ in
				
				self?.share()
			}))
		}
		
		if !consumables.isEmpty {
			
			children.append(UIAction(title: String(key: "list.export.action"), image: UIImage(systemName: "square.and.arrow.up"), handler: { [weak self] _ in
				
				self?.export()
			}))
			
			if LY_User.current?.isAdmin ?? false {
				
				children.append(UIAction(title: String(key: "list.publish.action"), image: UIImage(systemName: "icloud.and.arrow.up"), handler: { [weak self] _ in
					
					self?.publish()
				}))
			}
		}
		
		children.append(UIAction(title: String(key: "list.delete.action"), image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
			
			self?.delete()
		})
		
		return .init(children: children)
	}
	
	public func rename() {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = String(key: "list.alert.edit.title")
		alertController.add(String(key: "list.alert.create.label"))
		
		let emojiButton:LY_Button = .init() { button in
			
			let picker = LY_List_Custom_EmojiPicker(sourceView: button)
			picker.handler = { emoji in
				
				button?.title = emoji
				button?.configuration?.contentInsets = .init(top: 0, leading: UI.Margins, bottom: 0, trailing: 0)
			}
			UI.MainController.present(picker, animated: true)
		}
		emojiButton.style = .transparent
		emojiButton.title = emoji
		emojiButton.configuration?.contentInsets = .init(top: 0, leading: UI.Margins, bottom: 0, trailing: 0)
		
		let colorWheel:UIColorWell = .init()
		colorWheel.selectedColor = color?.color
		
		let colorWheelView:UIView = .init()
		colorWheelView.addSubview(colorWheel)
		colorWheel.snp.makeConstraints { make in
			make.top.bottom.left.equalToSuperview()
			make.right.equalToSuperview().inset(UI.Margins)
		}
		
		let textField:LY_TextField = .init()
		textField.placeholder = String(key: "list.alert.create.textField.placeholder")
		textField.text = name
		textField.isMandatory = true
		textField.leftView = emojiButton
		textField.leftViewMode = .always
		textField.rightView = colorWheelView
		textField.rightViewMode = .always
		alertController.add(textField)
		
		let button:LY_Button = .init(String(key: "list.alert.create.button")) { [weak self] button in
			
			button?.isLoading = true
			
			self?.emoji = emojiButton.title
			self?.color = colorWheel.selectedColor?.hexString
			self?.name = textField.text
			self?.updateCustom({ error in
				
				button?.isLoading = false
				
				alertController.close() {
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						LY_AlertView.present(title: String(key: "list.alert.edit.success.alert"), preset: .done)
						
					}
				}
			})
		}
		button.isEnabled = false
		alertController.contentStackView.addArrangedSubview(button)
		
		textField.changeHandler = { textField in
			
			button.isEnabled = !(textField?.text?.isEmpty ?? true)
		}
		textField.returnHandler = { _ in
			
			if button.isEnabled {
				
				button.sendActions(for: .touchUpInside)
			}
		}
		
		textField.changeHandler?(textField)
		
		alertController.addCancelButton()
		alertController.present {
			
			textField.becomeFirstResponder()
		}
	}
	
	public func pin() {
		
		isPinned = !(isPinned ?? false)
		updateCustom({ [weak self] error in
			
			if let error = error {
				
				LY_Alert_Controller.present(error)
				self?.isPinned = !(self?.isPinned ?? false)
			}
			else {
				
				LY_AlertView.present(title: String(key: self?.isPinned ?? false ? "list.pin.on.succes" : "list.pin.off.success"), preset: .custom(UIImage(systemName: self?.isPinned ?? false ? "pin" : "pin.slash")!))
			}
		})
	}
	
	public func lock() {
		
		isLocked = !(isLocked ?? true)
		updateCustom { [weak self] error in
			
			if let error = error {
				
				self?.isLocked = !(self?.isLocked ?? true)
				LY_Alert_Controller.present(error)
			}
			else {
				
				LY_AlertView.present(title: String(key: self?.isLocked ?? false ? "list.lock.succes.alert" : "list.unlock.succes.alert"), preset: .custom(UIImage(systemName: self?.isLocked ?? false ? "lock" : "lock.open")!))
			}
		}
	}
	
	public func share() {
		
		LY_Ads.shared.presentRewardedInterstitial(LY_Ads.Identifiers.FullScreen.CustomShare) { [weak self] in
			
			let alertController:LY_List_Custom_Share_AlertController = .init()
			alertController.list = self
			alertController.present()
		}
	}
	
	public func publish() {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = String(key: "list.publish.alert.title")
		alertController.add(String(key: "list.publish.alert.content.0"))
		alertController.add(String(key: "list.publish.alert.content.1"))
		alertController.add(String(key: "list.publish.alert.content.2"))
		
		let tagTextField:LY_TextField = .init()
		tagTextField.placeholder = String(key: "list.publish.alert.tag")
		tagTextField.type = .select
		tagTextField.selectButton?.showsMenuAsPrimaryAction = true
		alertController.add(tagTextField)
		
		let dietTextField:LY_TextField = .init()
		dietTextField.text = diet?.name
		dietTextField.placeholder = String(key: "list.publish.alert.diet")
		dietTextField.type = .select
		dietTextField.selectButton?.showsMenuAsPrimaryAction = true
		alertController.add(dietTextField)
		
		let button = alertController.addButton(title: String(key: "list.publish.alert.button")) { [weak self] button in
			
			button?.isLoading = true
			
			self?.saveInspirations({ error in
				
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
		button.isEnabled = tag != nil && diet != nil
		
		tagTextField.selectButton?.menu = .init(children: LY_List.Tag.Style.allCases.filter({ $0 != .Custom }).compactMap({ style in
			
			UIAction(title: style.name, handler: { [weak self] _ in
				
				self?.tag = .init()
				self?.tag?.style = style
				tagTextField.text = style.name
				
				button.isEnabled = self?.tag != nil && self?.diet != nil
			})
		}))
		dietTextField.selectButton?.menu = .init(children: LY_List.Diet.allCases.compactMap({ diet in
			
			UIAction(title: diet.name, handler: { [weak self] _ in
				
				self?.diet = diet
				dietTextField.text = diet.name
				
				button.isEnabled = self?.tag != nil && self?.diet != nil
			})
		}))
		
		alertController.addCancelButton()
		alertController.present()
	}
	
	public func export() {
		
		LY_Ads.shared.presentRewardedInterstitial(LY_Ads.Identifiers.FullScreen.CustomShare) { [weak self] in
			
			let consumables = self?.consumables.compactMap({ $0.fullName }).map({ "• \($0)" })
			let strings = [self?.fullName, consumables?.compactMap({ $0 }).joined(separator: "\n"), self?.description?.rtfAttributedString?.string].compactMap({ $0 }).joined(separator: "\n\n")
			
			UI.MainController.present(UIActivityViewController(activityItems: [strings], applicationActivities: nil), animated: true, completion: nil)
		}
	}
	
	public func delete() {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = name
		alertController.add(String(key: "list.alert.delete.label"))
		
		let synchSwitch:LY_Switch = .init()
		synchSwitch.isOn = false
		
		if isOwner ?? false && !(shares?.filter({ $0.isSynch ?? false }).isEmpty ?? true) {
			
			let stackView:UIStackView = .init(arrangedSubviews: [synchSwitch,LY_Label(String(key: "Voulez-vous aussi supprimer cette liste chez les autres personnes à qui vous l'avez partagé ?"))])
			stackView.axis = .horizontal
			stackView.spacing = UI.Margins
			stackView.alignment = .center
			alertController.add(stackView)
		}
		
		let button = alertController.addButton(title: String(key: "list.alert.delete.button")) { [weak self] button in
			
			alertController.close {
				
				self?.deleteCustom(recursively: synchSwitch.isOn) { error in
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						LY_AlertView.present(title: String(key: "list.alert.delete.success.alert"), preset: .done)
					}
				}
			}
		}
		button.isDelete = true
		alertController.addCancelButton()
		alertController.present()
	}
	
	public func isDateMatchingSchedule(_ dateToCheck: Date) -> ScheduleDate? {
		
		guard let scheduleDates = scheduleDates else { return nil }
		
		let calendar = Calendar.current
		
		for scheduleDate in scheduleDates {
			
			var state = false
			
			if let startDate = scheduleDate.start, let endDate = scheduleDate.end {
				
				switch scheduleDate.recurrence {
				case .never, .none:
					
					state = calendar.isDate(startDate, inSameDayAs: dateToCheck) || calendar.isDate(endDate, inSameDayAs: dateToCheck)
					
				case .daily:
					
					state = true
					
				case .weekly:
					
					let startComponents = calendar.dateComponents([.weekday], from: startDate)
					let endComponents = calendar.dateComponents([.weekday], from: endDate)
					let distantComponents = calendar.dateComponents([.weekday], from: dateToCheck)
					
					state = startComponents.weekday == distantComponents.weekday || endComponents.weekday == distantComponents.weekday
					
				case .monthly:
					
					let startComponents = calendar.dateComponents([.day], from: startDate)
					let endComponents = calendar.dateComponents([.day], from: endDate)
					let distantComponents = calendar.dateComponents([.day], from: dateToCheck)
					
					state = startComponents.day == distantComponents.day || endComponents.day == distantComponents.day
					
				case .annually:
					
					let startComponents = calendar.dateComponents([.day,.month], from: startDate)
					let endComponents = calendar.dateComponents([.day,.month], from: endDate)
					let distantComponents = calendar.dateComponents([.day,.month], from: dateToCheck)
					
					state = (startComponents.day == distantComponents.day && startComponents.month == distantComponents.month) ||
					(endComponents.day == distantComponents.day && endComponents.month == distantComponents.month)
				}
			}
			
			if state {
				
				return scheduleDate
			}
		}
		
		return nil
	}
}

extension [LY_List] {
	
	public func regroupAndSort(for date:Date?) -> [Dictionary<String, [LY_List]?>.Element] {
		
		var dict:[String:[LY_List]?] = .init()
		
		let dateFormatter:DateFormatter = .init()
		dateFormatter.dateFormat = "HH:mm"
		
		self.sorted(for: date)?.forEach { list in
			
			let scheduleDate = list.isDateMatchingSchedule(date ?? Date())
			
			if let startDate = scheduleDate?.start, let endDate = scheduleDate?.end {
				
				let key = [String(key: "menu.date.fromTo.start"),dateFormatter.string(from: startDate),String(key: "menu.date.fromTo.end"),dateFormatter.string(from: endDate)].joined(separator: " ")
				
				var lists = dict[key] ?? .init()
				lists?.append(list)
				dict[key] = lists
			}
		}
		
		return dict.sorted(by: { lhsDict, rhsDict in
			
			return lhsDict.key <= rhsDict.key
		})
	}
	
	private func sorted(for date:Date?) -> [LY_List]? {
		
		return sorted(by: {
			
			if let date = date {
				
				let lhsScheduleDate = $0.isDateMatchingSchedule(date)
				let rhsScheduleDate = $1.isDateMatchingSchedule(date)
				
				if let lhsStartDate = lhsScheduleDate?.start, let rhsStartDate = rhsScheduleDate?.start {
					
					let lhsHour = Calendar.current.component(.hour, from: lhsStartDate)
					let rhsHour = Calendar.current.component(.hour, from: rhsStartDate)
					return lhsHour >= rhsHour
				}
			}
			
			return false
		})
	}
}

extension LY_List.Consumable {
	
	public func addTag() {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = String(key: "Catégorie")
		alertController.add(String(key: "Ajouter un catégorie à cet élément"))
		
	}
	
	public func rename(source:LY_List?, _ completion:((((Error?)->Void)?)->Void)?) {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = String(key: "consumable.alert.rename.title")
		
		let textField:LY_TextField = .init()
		textField.placeholder = String(key: "consumable.alert.rename.textField.placeholder")
		textField.text = name
		textField.isMandatory = true
		alertController.add(textField)
		
		let tagsView:LY_TagsView = .init()
		tagsView.isHidden = true
		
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
		
		let mostUsedClosure:(()->Void) = {
			
			fillTagsView(textField.text?.isEmpty ?? false ? LY_List.Consumable.mostUsed?.filter({
				
				$0.name?.folding(options: .diacriticInsensitive, locale: nil) != textField.text?.folding(options: .diacriticInsensitive, locale: nil) &&
				!(source?.consumables.contains($0) ?? false)
			}) : nil)
		}
		
		alertController.add(tagsView)
		mostUsedClosure()
		
		let button = alertController.addButton(title: String(key: "consumable.alert.rename.button")) { [weak self] button in
			
			self?.name = textField.text
			
			button?.isLoading = true
			
			completion?({ error in
				
				button?.isLoading = false
				
				alertController.close() {
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						LY_AlertView.present(title: String(key: "consumable.alert.rename.success.alert"), preset: .done)
					}
				}
			})
		}
		
		textField.changeHandler = { textField in
			
			button.isEnabled = !(textField?.text?.isEmpty ?? true)
			
			let searchedConsumables = LY_User.current?.consumables.filter({
				
				$0.name?.folding(options: .diacriticInsensitive, locale: nil).localizedCaseInsensitiveContains(textField?.text ?? "") ?? false &&
				$0.name?.folding(options: .diacriticInsensitive, locale: nil) != textField?.text?.folding(options: .diacriticInsensitive, locale: nil) &&
				!(source?.consumables.contains($0) ?? true)
			})
			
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
	
	public func copy(source:LY_List?) {
		
		let alertController = LY_Alert_Controller.presentLoading()
		
		LY_List.getAllCustom { [weak self] lists, error in
			
			alertController.close() {
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					let lc_lists = lists?.filter({ $0 != source })
					
					if lc_lists?.isEmpty ?? true {
						
						LY_Alert_Controller.present(LY_Error("placeholder.empty.content"))
					}
					else {
						
						let alertController:LY_Alert_Controller = .init()
						alertController.title = String(key: "consumable.alert.copy.title")
						alertController.add(String(key: "consumable.alert.copy.content"))
						
						lc_lists?.forEach({ list in
							
							let button = alertController.addButton(title: list.fullName) { [weak self] button in
								
								button?.isLoading = true
								
								if let existingConsumable = list.consumables.first(where: { $0 == self }) {
									
									existingConsumable.quantity = (existingConsumable.quantity ?? 0) + (self?.quantity ?? 0)
								}
								else if let consumable = self {
									
									list.consumables.append(consumable)
								}
								
								list.updateCustom { error in
									
									button?.isLoading = false
									
									alertController.close() {
										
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
	
	public func delete(source:LY_List?, _ completion:((((Error?)->Void)?)->Void)?) {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = name
		alertController.add(String(key: "consumable.alert.delete.label"))
		
		let button = alertController.addButton(title: String(key: "consumable.alert.delete.button")) { [weak self] button in
			
			button?.isLoading = true
			
			if let consumable = self, let index = source?.consumables.firstIndex(of: consumable) {
				
				source?.consumables.remove(at: index)
			}
			
			completion?({ error in
				
				button?.isLoading = false
				
				alertController.close() {
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						LY_AlertView.present(title: String(key: "consumable.alert.delete.success.alert"), preset: .done)
					}
				}
			})
		}
		button.isDelete = true
		alertController.addCancelButton()
		alertController.present()
	}
	
	public func move(source:LY_List?) {
		
		let alertController = LY_Alert_Controller.presentLoading()
		
		LY_List.getAllCustom { [weak self] lists, error in
			
			alertController.close() {
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					let lc_lists = lists?.filter({ $0 != source })
					
					if lc_lists?.isEmpty ?? true {
						
						LY_Alert_Controller.present(LY_Error("placeholder.empty.content"))
					}
					else {
						
						let alertController:LY_Alert_Controller = .init()
						alertController.title = String(key: "consumable.alert.move.title")
						alertController.add(String(key: "consumable.alert.move.content"))
						
						lc_lists?.forEach({ list in
							
							let button = alertController.addButton(title: list.fullName) { [weak self] button in
								
								button?.isLoading = true
								
								if let existingConsumable = list.consumables.first(where: { $0 == self }) {
									
									existingConsumable.quantity = (existingConsumable.quantity ?? 0) + (self?.quantity ?? 0)
								}
								else if let consumable = self {
									
									list.consumables.append(consumable)
								}
								
								list.updateCustom { error in
									
									button?.isLoading = false
									
									if let error = error {
										
										alertController.close() {
											
											LY_Alert_Controller.present(error)
										}
									}
									else {
										
										if let consumable = self, let index = source?.consumables.firstIndex(of: consumable) {
											
											source?.consumables.remove(at: index)
										}
										
										button?.isLoading = true
										
										source?.updateCustom { error in
											
											button?.isLoading = false
											
											alertController.close() {
												
												if let error = error {
													
													LY_Alert_Controller.present(error)
												}
												else {
													
													LY_AlertView.present(title: String(key: "consumable.alert.move.success.alert"), preset: .done)
												}
											}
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



extension LY_List.ScheduleDate.Recurrence {
	
	public var name:String {
		
		return String(key: "menu.program.alert.list.recurrence.name.\(rawValue)")
	}
}
