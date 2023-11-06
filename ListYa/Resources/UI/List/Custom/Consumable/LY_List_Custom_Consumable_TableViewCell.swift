//
//  LY_List_Custom_Consumable_TableViewCell.swift
//  ListYa
//
//  Created by BLIN Michael on 21/03/2023.
//

import Foundation
import UIKit

public class LY_List_Custom_Consumable_TableViewCell : LY_List_Consumable_TableViewCell {
	
	public var list:LY_List? {
		
		didSet {
			
			quantityStepper.isHidden = list?.isLocked ?? false
		}
	}
	public override var consumable: LY_List.Consumable? {
		
		didSet {
			
			let status = consumable?.status == .Checked
			
			contentView.isUserInteractionEnabled = !status
			
			statusButton.style = .tinted
			statusButton.image = status ? UIImage(systemName: "checkmark")?.applyingSymbolConfiguration(.init(scale: .small)) : nil
			statusButton.configuration?.background.cornerRadius = (1.5*UI.Margins)/2.5
			
			titleLabel.textColor = Colors.Content.Text.withAlphaComponent(status ? 0.5 : 1.0)
			titleLabel.strikeThrough(status)
			
			quantityStepper.consumable = consumable
		}
	}
	public var deleteHandler:((LY_List.Consumable?)->Void)?
	public var renameHandler:((LY_List.Consumable?)->Void)?
	public var moveHandler:((LY_List.Consumable?)->Void)?
	public var copyHandler:((LY_List.Consumable?)->Void)?
	public var quantityHandler:((LY_List.Consumable?)->Void)?
	public lazy var statusButton:LY_Button = {
		
		$0.isUserInteractionEnabled = false
		$0.isPrimary = false
		$0.style = .bordered
		$0.snp.makeConstraints { make in
			make.size.equalTo(1.5*UI.Margins)
		}
		$0.configuration?.background.cornerRadius = (1.5*UI.Margins)/2.5
		return $0
		
	}(LY_Button())
	public lazy var quantityStepper:LY_List_Custom_Consumable_Stepper = {
		
		$0.handler = { [weak self] consumable in

			self?.quantityHandler?(self?.consumable)
		}
		return $0
		
	}(LY_List_Custom_Consumable_Stepper())
	private lazy var editButton:LY_Button = {
		
		$0.style = .transparent
		$0.image = UIImage(systemName: "slider.vertical.3")
		$0.configuration?.baseForegroundColor =  Colors.Content.Text.withAlphaComponent(0.5)
		$0.showsMenuAsPrimaryAction = true
		$0.menu = menu
		$0.configuration?.contentInsets = .zero
		$0.snp.makeConstraints { make in
			make.size.equalTo(2*UI.Margins)
		}
		return $0
		
	}(LY_Button())
	public var menu:UIMenu? {
		
		get{
			
			var children:[UIMenuElement] = .init()
			
			children.append(UIAction(title: String(key: "consumable.rename.action"), image: UIImage(systemName: "textformat")) { [weak self] action in
				
				self?.rename()
			})
			
			children.append(UIAction(title: String(key: "consumable.copy.action"), image: UIImage(systemName: "doc.on.doc")) { [weak self] action in
				
				self?.copy()
			})
			
			children.append(UIAction(title: String(key: "consumable.move.action"), image: UIImage(systemName: "tray.and.arrow.down")) { [weak self] action in
				
				self?.move()
			})
			
			children.append(UIAction(title: String(key: "consumable.delete.action"), image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] action in
				
				self?.delete()
			})
			
			return .init(children: children)
		}
	}
	public var trailingSwipeActionsConfiguration:UISwipeActionsConfiguration {
		
		get{
			
			var actionsArray:[UIContextualAction] = .init()
			
			let deleteContextualAction:UIContextualAction = .init(style: .destructive, title: String(key: "consumable.delete.action")) { [weak self] _, _, completion in
				
				self?.delete()
				completion(true)
			}
			deleteContextualAction.image = UIImage(systemName: "trash")
			deleteContextualAction.backgroundColor = Colors.Button.Delete.Background
			actionsArray.append(deleteContextualAction)
			
			let moveContextualAction:UIContextualAction = .init(style: .destructive, title: String(key: "consumable.move.action")) { [weak self] _, _, completion in
				
				self?.move()
				completion(true)
			}
			moveContextualAction.image = UIImage(systemName: "tray.and.arrow.down")
			moveContextualAction.backgroundColor = Colors.Primary
			actionsArray.append(moveContextualAction)
			
			let copyContextualAction:UIContextualAction = .init(style: .destructive, title: String(key: "consumable.copy.action")) { [weak self] _, _, completion in
				
				self?.copy()
				completion(true)
			}
			copyContextualAction.image = UIImage(systemName: "doc.on.doc")
			copyContextualAction.backgroundColor = Colors.Tertiary
			actionsArray.append(copyContextualAction)
			
			let renameContextualAction:UIContextualAction = .init(style: .normal, title: String(key: "consumable.rename.action")) { [weak self] _, _, completion in
				
				self?.rename()
				completion(true)
			}
			renameContextualAction.image = UIImage(systemName: "textformat")
			renameContextualAction.backgroundColor = Colors.Secondary
			actionsArray.append(renameContextualAction)
			
			let actionsConfiguration:UISwipeActionsConfiguration = .init(actions: actionsArray)
			actionsConfiguration.performsFirstActionWithFullSwipe = true
			return actionsConfiguration
		}
	}
	
	public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
		
		super.init(style: style, reuseIdentifier: reuseIdentifier)
		
		containerStackView.insertArrangedSubview(statusButton, at: 0)
		containerStackView.addArrangedSubview(quantityStepper)
		containerStackView.addArrangedSubview(editButton)
		
		containerStackView.snp.makeConstraints { make in
			make.height.greaterThanOrEqualTo(quantityStepper)
		}
	}
	
	required init?(coder aDecoder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		UIView.animate {
			
			self.statusButton.isHidden = editing
			self.statusButton.alpha = self.statusButton.isHidden ? 0.0 : 1.0
			self.statusButton.superview?.layoutIfNeeded()
			
			self.quantityLabel.isHidden = !(editing || self.list?.isLocked ?? false)
			self.quantityLabel.alpha = self.quantityLabel.isHidden ? 0.0 : 1.0
			self.quantityLabel.superview?.layoutIfNeeded()
			
			self.quantityStepper.isHidden = editing || self.list?.isLocked ?? false
			self.quantityStepper.alpha = self.quantityStepper.isHidden ? 0.0 : 1.0
			self.quantityStepper.superview?.layoutIfNeeded()
			
			self.editButton.isHidden = !editing
			self.editButton.alpha = self.editButton.isHidden ? 0.0 : 1.0
			self.editButton.superview?.layoutIfNeeded()
		}
	}
	
	private func rename() {
		
		renameHandler?(consumable)
	}
	
	private func move() {
		
		moveHandler?(consumable)
	}
	
	private func copy() {
		
		copyHandler?(consumable)
	}
	
	private func delete() {
		
		deleteHandler?(consumable)
	}
}
