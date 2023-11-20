//
//  LY_List_Inspiration_TableViewCell.swift
//  ListYa
//
//  Created by BLIN Michael on 11/05/2023.
//

import Foundation
import UIKit

public class LY_List_Inspiration_TableViewCell : LY_List_TableViewCell {
	
	public override class var identifier: String {
		
		return "listInspirationTableViewCellIdentifier"
	}
	public var favoriteHandler:(()->Void)?
	public var updateHandler:(()->Void)?
	public var deleteHandler:(()->Void)?
	public override var list: LY_List? {
		
		didSet {
			
			tagLabel.text = list?.tag?.name
			tagLabel.isHidden = tagLabel.text?.isEmpty ?? true
			
			dietLabel.text = list?.diet?.name
			dietLabel.isHidden = dietLabel.text?.isEmpty ?? true
			
			if let upVotesCount = list?.votesUpCount, upVotesCount > 0 {
				
				votesLabel.text = "👍 " + (upVotesCount > 999 ? String(key: "lists.inspirations.vote.max") : "\(upVotesCount)")
			}
			else {
				
				votesLabel.text = nil
			}
			
			votesLabel.isHidden = votesLabel.text?.isEmpty ?? true
			
			let favoriteState = list?.isInspirationsFavorite ?? false
			favoriteButton.image = UIImage(systemName: favoriteState ? "star.fill" : "star")?.applyingSymbolConfiguration(.init(scale: .small))
			favoriteButton.configuration?.baseForegroundColor =  favoriteState ? Colors.Primary : Colors.Content.Text.withAlphaComponent(0.5)
			
			editButton.menu = menu
			editButton.isHidden = !(LY_User.current?.isAdmin ?? false)
		}
	}
	private lazy var tagsStackView:UIStackView = {
		
		$0.axis = .horizontal
		$0.spacing = UI.Margins/2
		$0.alignment = .center
		return $0
		
	}(UIStackView(arrangedSubviews: [tagLabel,dietLabel,votesLabel]))
	private lazy var tagLabel:LY_Label = {
		
		$0.backgroundColor = Colors.Primary
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-4)
		$0.textAlignment = .center
		$0.textColor = .white
		$0.contentInsets = .init(horizontal: UI.Margins/5)
		$0.numberOfLines = 1
		$0.snp.makeConstraints { make in
			make.height.equalTo(UI.Margins)
		}
		$0.layer.cornerRadius = UI.Margins/2.5
		return $0
		
	}(LY_Label())
	private lazy var dietLabel:LY_Label = {
		
		$0.backgroundColor = Colors.Secondary
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-4)
		$0.textAlignment = .center
		$0.textColor = .white
		$0.contentInsets = .init(horizontal: UI.Margins/5)
		$0.numberOfLines = 1
		$0.snp.makeConstraints { make in
			make.height.equalTo(UI.Margins)
		}
		$0.layer.cornerRadius = UI.Margins/2.5
		return $0
		
	}(LY_Label())
	private lazy var votesLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-4)
		$0.textAlignment = .center
		$0.textColor = Colors.Content.Text.withAlphaComponent(0.5)
		$0.backgroundColor = Colors.Content.Text.withAlphaComponent(0.1)
		$0.contentInsets = .init(horizontal: UI.Margins/5)
		$0.snp.makeConstraints { make in
			make.height.equalTo(UI.Margins)
		}
		$0.layer.cornerRadius = UI.Margins/2.5
		return $0
		
	}(LY_Label())
	private lazy var favoriteButton:LY_Button = {
		
		$0.style = .transparent
		$0.snp.makeConstraints { make in
			make.size.equalTo(1.5*UI.Margins)
		}
		return $0
		
	}(LY_Button(){ [weak self] _ in
		
		self?.favorite()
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
	public var menu:UIMenu? {
		
		get{
			
			var children:[UIMenuElement] = .init()
			
			let favoriteState = list?.isInspirationsFavorite ?? false
			
			children.append(UIAction(title: String(key: "lists.inspirations.favorites.action"), image: UIImage(systemName: favoriteState ? "star.slash" : "star")) { [weak self] _ in
				
				self?.favorite()
			})
			
			if LY_User.current?.isAdmin ?? false {
				
				children.append(UIAction(title: String(key: "list.rename.action"), image: UIImage(systemName: "textformat")) { [weak self] _ in
					
					self?.update()
				})
				
				children.append(UIAction(title: String(key: "list.delete.action"), image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
					
					self?.delete()
				})
			}
			
			return .init(children: children)
		}
	}
	public var trailingSwipeActionsConfiguration:UISwipeActionsConfiguration {
		
		get{
			
			var actionsArray:[UIContextualAction] = .init()
			
			if LY_User.current?.isAdmin ?? false {
				
				let deleteContextualAction:UIContextualAction = .init(style: .destructive, title: String(key: "list.delete.action")) { [weak self] _, _, completion in
					
					self?.delete()
					
					completion(true)
				}
				deleteContextualAction.image = UIImage(systemName: "trash")
				deleteContextualAction.backgroundColor = Colors.Button.Delete.Background
				actionsArray.append(deleteContextualAction)
				
				let renameContextualAction:UIContextualAction = .init(style: .normal, title: String(key: "list.rename.action")) { [weak self] _, _, completion in
					
					self?.update()
					
					completion(true)
				}
				renameContextualAction.image = UIImage(systemName: "textformat")
				renameContextualAction.backgroundColor = Colors.Tertiary
				actionsArray.append(renameContextualAction)
			}
			
			let favoriteState = list?.isInspirationsFavorite ?? false
			
			let favoriteContextualAction:UIContextualAction = .init(style: .normal, title: String(key: "lists.inspirations.favorites.action")) { [weak self] _, _, completion in
				
				self?.favorite()
				
				completion(true)
			}
			favoriteContextualAction.image = UIImage(systemName: favoriteState ? "star.slash" : "star")
			favoriteContextualAction.backgroundColor = Colors.Primary
			actionsArray.append(favoriteContextualAction)
			
			let actionsConfiguration:UISwipeActionsConfiguration = .init(actions: actionsArray)
			actionsConfiguration.performsFirstActionWithFullSwipe = true
			
			return actionsConfiguration
		}
	}
	
	public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
		
		super.init(style: style, reuseIdentifier: reuseIdentifier)
		
		detailsStackView.insertArrangedSubview(tagsStackView, at: 0)
		detailsStackView.setCustomSpacing(UI.Margins/2, after: tagsStackView)
		detailsStackView.alignment = .leading
		contentStackView.addArrangedSubview(editButton)
		contentStackView.addArrangedSubview(favoriteButton)
	}
	
	required init?(coder aDecoder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		if LY_User.current?.isAdmin ?? false {
			
			UIView.animate {
				
				self.favoriteButton.isHidden = editing
				self.favoriteButton.alpha = self.favoriteButton.isHidden ? 0.0 : 1.0
				self.favoriteButton.superview?.layoutIfNeeded()
				
				self.editButton.isHidden = !editing
				self.editButton.alpha = self.editButton.isHidden ? 0.0 : 1.0
				self.editButton.superview?.layoutIfNeeded()
			}
		}
	}
	
	private func favorite() {
		
		let favoriteState = list?.isInspirationsFavorite ?? false
		
		if favoriteState {
			
			list?.deleteInspirationsFavorite({ [weak self] error in
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					LY_AlertView.present(title: String(key: "lists.inspirations.tip.favorite.delete.success"), preset: .custom(UIImage(systemName: "star.slash")!))
					self?.favoriteHandler?()
				}
			})
		}
		else {
			
			list?.saveInspirationsFavorite({ [weak self] error in
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					LY_AlertView.present(title: String(key: "lists.inspirations.tip.favorite.add.success"), preset: .custom(UIImage(systemName: "star")!))
					self?.favoriteHandler?()
				}
			})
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
			self?.list?.updateInspirations({ [weak self] error in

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

			self?.list?.deleteInspirations() { error in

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
}
