//
//  LY_List_Custom_TableViewCell.swift
//  ListYa
//
//  Created by BLIN Michael on 11/05/2023.
//

import Foundation
import UIKit

public class LY_List_Custom_TableViewCell : LY_List_TableViewCell {
	
	public override class var identifier: String {
		
		return "listCustomTableViewCellIdentifier"
	}
	public override var list: LY_List? {
		
		didSet {
			
			let pinState = list?.isPinned ?? false
			
			emojiView.snp.remakeConstraints { make in
				make.size.equalTo((pinState ? 2 : 4) * UI.Margins)
			}
			emojiView.layer.cornerRadius = ((pinState ? 2 : 4) * UI.Margins)/2.5
			
			emojiLabel.font = pinState ? Fonts.Content.Title.H4 : Fonts.Content.Title.H1
			
			progressView.backgroundColor = list?.color?.color.withAlphaComponent(0.25)
			
			var progress = 0.0
			
			if list?.consumables.count != 0 {
				
				progress = Double(list?.consumables.checked?.count ?? 0)/Double(list?.consumables.count ?? 1)
			}
			
			progressView.snp.removeConstraints()
			progressView.snp.makeConstraints { make in
				make.left.bottom.right.equalTo(emojiView)
				make.height.equalTo(emojiView).multipliedBy(progress)
			}
			
			lockImageView.isHidden = !(list?.isLocked ?? false)
			
			titleLabel.font = pinState ? Fonts.Content.Title.H4 : Fonts.Content.Title.H3
			
			creationDateLabel.isHidden = pinState
			
			if !(list?.isComplete ?? false) {
				
				let count = list?.consumables.unchecked?.map({ $0.fullName }).count ?? 0
				consumablesLabel.text = String(key: "list.completion.label") + " \(Int(progress*100.0))% (\(count) " + String(key: count < 2 ? "list.unchecked.label.single" : "list.unchecked.label.multiple") + ")"
				consumablesLabel.isHidden = consumablesLabel.text?.isEmpty ?? true
			}
			else {
				
				consumablesLabel.text = nil
			}
			
			backgroundColor = pinState ? Colors.Primary.withAlphaComponent(0.1) : nil
			pinButton.image = UIImage(systemName: pinState ? "pin.slash" : "pin")?.applyingSymbolConfiguration(.init(scale: .small))
			pinButton.configuration?.baseForegroundColor =  Colors.Content.Text.withAlphaComponent(0.5)
			
			editButton.menu = menu
		}
	}
	private lazy var progressView:UIView = .init()
	private lazy var lockImageView:UIImageView = {
		
		$0.backgroundColor = .white
		$0.tintColor = .lightGray
		$0.contentMode = .scaleAspectFit
		$0.layer.cornerRadius = (1.25*UI.Margins)/2
		$0.snp.makeConstraints { make in
			make.size.equalTo(1.25*UI.Margins)
		}
		return $0
		
	}(UIImageView(image: UIImage(systemName: "lock.circle.fill")))
	private lazy var consumablesLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-4)
		$0.textColor = Colors.Content.Text.withAlphaComponent(0.5)
		return $0
		
	}(LY_Label())
	private lazy var pinButton:LY_Button = {
		
		$0.style = .transparent
		$0.image = UIImage(systemName: "pin")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.configuration?.baseForegroundColor =  Colors.Content.Text.withAlphaComponent(0.5)
		$0.snp.makeConstraints { make in
			make.size.equalTo(1.5*UI.Margins)
		}
		return $0
		
	}(LY_Button(){ [weak self] _ in
		
		self?.pin()
	})
	private lazy var editButton:LY_Button = {
		
		$0.style = .transparent
		$0.image = UIImage(systemName: "slider.vertical.3")
		$0.configuration?.baseForegroundColor =  Colors.Content.Text.withAlphaComponent(0.5)
		$0.showsMenuAsPrimaryAction = true
		$0.configuration?.contentInsets = .zero
		$0.snp.makeConstraints { make in
			make.size.equalTo(2*UI.Margins)
		}
		return $0
		
	}(LY_Button())
	public var pinHandler:(()->Void)?
	public var updateHandler:(()->Void)?
	public var deleteHandler:(()->Void)?
	public var menu:UIMenu? {
		
		get{
			
			var children:[UIMenuElement] = .init()
			
			let pinState = list?.isPinned ?? false
			
			children.append(UIAction(title: String(key: pinState ? "list.pin.off.action" : "list.pin.on.action"), image: UIImage(systemName: pinState ? "pin.slash" : "pin")) { [weak self] _ in
				
				self?.pin()
			})
			
			if list?.isOwner ?? false {
				
				children.append(UIAction(title: String(key: "list.share.action"), image: UIImage(systemName: "paperplane")) { [weak self] _ in
					
					self?.share()
				})
				
				let isLocked = list?.isLocked ?? false
				
				children.append(UIAction(title: String(key: isLocked ? "list.unlock.action" : "list.lock.action"), image: UIImage(systemName: isLocked ? "lock.open" : "lock")) { [weak self] _ in
					
					self?.lock()
				})
				
				children.append(UIAction(title: String(key: "list.edit.action"), image: UIImage(systemName: "square.and.pencil")) { [weak self] _ in
					
					self?.update()
				})
			}
			
			children.append(UIAction(title: String(key: "list.delete.action"), image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
				
				self?.delete()
			})
			
			return .init(children: children)
		}
	}
	public var trailingSwipeActionsConfiguration:UISwipeActionsConfiguration {
		
		get{
			
			var actionsArray:[UIContextualAction] = .init()
			
			let deleteContextualAction:UIContextualAction = .init(style: .destructive, title: String(key: "list.delete.action")) { [weak self] _, _, completion in
				
				self?.delete()
				
				completion(true)
			}
			deleteContextualAction.image = UIImage(systemName: "trash")
			deleteContextualAction.backgroundColor = Colors.Button.Delete.Background
			actionsArray.append(deleteContextualAction)
			
			if list?.isOwner ?? false {
				
				let renameContextualAction:UIContextualAction = .init(style: .normal, title: String(key: "list.edit.action")) { [weak self] _, _, completion in
					
					self?.update()
					
					completion(true)
				}
				renameContextualAction.image = UIImage(systemName: "square.and.pencil")
				renameContextualAction.backgroundColor = Colors.Tertiary
				actionsArray.append(renameContextualAction)
				
				let isLocked = list?.isLocked ?? false
				
				let lockContextualAction:UIContextualAction = .init(style: .normal, title: String(key: isLocked ? "list.unlock.action" : "list.lock.action")) { [weak self] _, _, completion in
					
					self?.lock()
					
					completion(true)
				}
				lockContextualAction.image = UIImage(systemName: isLocked ? "lock.open" : "lock")
				lockContextualAction.backgroundColor = .lightGray
				actionsArray.append(lockContextualAction)
				
				let shareContextualAction:UIContextualAction = .init(style: .normal, title: String(key: "list.share.action")) { [weak self] _, _, completion in
					
					self?.share()
					
					completion(true)
				}
				shareContextualAction.image = UIImage(systemName: "paperplane")
				shareContextualAction.backgroundColor = Colors.Secondary
				actionsArray.append(shareContextualAction)
			}
			
			let pinState = list?.isPinned ?? false
			
			let pinContextualAction:UIContextualAction = .init(style: .normal, title: String(key: pinState ? "list.pin.off.action" : "list.pin.on.action")) { [weak self] _, _, completion in
				
				self?.pin()
				
				completion(true)
			}
			pinContextualAction.image = UIImage(systemName: pinState ? "pin.slash" : "pin")
			pinContextualAction.backgroundColor = Colors.Primary
			actionsArray.append(pinContextualAction)
			
			let actionsConfiguration:UISwipeActionsConfiguration = .init(actions: actionsArray)
			actionsConfiguration.performsFirstActionWithFullSwipe = false
			
			return actionsConfiguration
		}
	}
	
	public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
		
		super.init(style: style, reuseIdentifier: reuseIdentifier)
		
		emojiView.insertSubview(progressView, at: 0)
		emojiView.superview?.addSubview(lockImageView)
		lockImageView.snp.makeConstraints { make in
			make.top.left.equalToSuperview().inset(-UI.Margins/4)
		}
		detailsStackView.addArrangedSubview(consumablesLabel)
		contentStackView.addArrangedSubview(pinButton)
		contentStackView.addArrangedSubview(editButton)
	}
	
	required init?(coder aDecoder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		UIView.animate {
			
			self.pinButton.isHidden = editing
			self.pinButton.alpha = self.pinButton.isHidden ? 0.0 : 1.0
			self.pinButton.superview?.layoutIfNeeded()
			
			self.editButton.isHidden = !editing
			self.editButton.alpha = self.editButton.isHidden ? 0.0 : 1.0
			self.editButton.superview?.layoutIfNeeded()
		}
	}
	
	private func pin() {
		
		list?.isPinned = !(list?.isPinned ?? false)
		list?.updateCustom({ [weak self] error in
			
			if let error = error {
				
				LY_Alert_Controller.present(error)
				self?.list?.isPinned = !(self?.list?.isPinned ?? false)
			}
			else {
				
				LY_AlertView.present(title: String(key: self?.list?.isPinned ?? false ? "list.pin.on.succes" : "list.pin.off.success"), preset: .custom(UIImage(systemName: self?.list?.isPinned ?? false ? "pin" : "pin.slash")!))
				self?.pinHandler?()
			}
		})
	}
	
	private func lock() {
		
		list?.isLocked = !(list?.isLocked ?? true)
		list?.updateCustom { [weak self] error in
			
			if let error = error {
				
				self?.list?.isLocked = !(self?.list?.isLocked ?? true)
				LY_Alert_Controller.present(error)
			}
			else {
				
				LY_AlertView.present(title: String(key: self?.list?.isLocked ?? false ? "list.lock.succes.alert" : "list.unlock.succes.alert"), preset: .custom(UIImage(systemName: self?.list?.isLocked ?? false ? "lock" : "lock.open")!))
				self?.updateHandler?()
			}
		}
	}
	
	private func update() {
		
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
		emojiButton.title = list?.emoji
		emojiButton.configuration?.contentInsets = .init(top: 0, leading: UI.Margins, bottom: 0, trailing: 0)
		
		let colorWheel:UIColorWell = .init()
		colorWheel.selectedColor = list?.color?.color
		
		let colorWheelView:UIView = .init()
		colorWheelView.addSubview(colorWheel)
		colorWheel.snp.makeConstraints { make in
			make.top.bottom.left.equalToSuperview()
			make.right.equalToSuperview().inset(UI.Margins)
		}
		
		let textField:LY_TextField = .init()
		textField.placeholder = String(key: "list.alert.create.textField.placeholder")
		textField.text = list?.name
		textField.isMandatory = true
		textField.leftView = emojiButton
		textField.leftViewMode = .always
		textField.rightView = colorWheelView
		textField.rightViewMode = .always
		alertController.add(textField)
		
		let button:LY_Button = .init(String(key: "list.alert.create.button")) { [weak self] button in
			
			button?.isLoading = true
			
			self?.list?.emoji = emojiButton.title
			self?.list?.color = colorWheel.selectedColor?.hexString
			self?.list?.name = textField.text
			self?.list?.updateCustom({ [weak self] error in
				
				button?.isLoading = false
				
				alertController.close() {
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						LY_AlertView.present(title: String(key: "list.alert.edit.success.alert"), preset: .done)
						self?.updateHandler?()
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
	
	private func delete() {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = list?.name
		alertController.add(String(key: "list.alert.delete.label"))
		
		let synchSwitch:LY_Switch = .init()
		synchSwitch.isOn = false
		
		if list?.isOwner ?? false && !(list?.shares?.filter({ $0.isSynch ?? false }).isEmpty ?? true) {
			
			let stackView:UIStackView = .init(arrangedSubviews: [synchSwitch,LY_Label(String(key: "Voulez-vous aussi supprimer cette liste chez les autres personnes à qui vous l'avez partagé ?"))])
			stackView.axis = .horizontal
			stackView.spacing = UI.Margins
			stackView.alignment = .center
			alertController.add(stackView)
		}
		
		let button = alertController.addButton(title: String(key: "list.alert.delete.button")) { [weak self] button in
			
			button?.isLoading = true
			
			self?.list?.deleteCustom(recursively: synchSwitch.isOn) { error in
				
				button?.isLoading = false
				
				alertController.close { [weak self] in
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						LY_AlertView.present(title: String(key: "list.alert.delete.success.alert"), preset: .done)
						
						self?.deleteHandler?()
					}
				}
			}
		}
		button.isDelete = true
		alertController.addCancelButton()
		alertController.present()
	}
	
	private func share() {
		
		let alertController:LY_List_Custom_Share_AlertController = .init()
		alertController.list = list
		alertController.present()
	}
}
