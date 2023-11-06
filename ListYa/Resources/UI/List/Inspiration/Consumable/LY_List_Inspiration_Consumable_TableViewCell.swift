//
//  LY_List_Inspiration_Consumable_TableViewCell.swift
//  ListYa
//
//  Created by BLIN Michael on 02/11/2023.
//

import Foundation
import UIKit

public class LY_List_Inspiration_Consumable_TableViewCell : LY_List_Consumable_TableViewCell {
	
	public var renameHandler:((LY_List.Consumable?)->Void)?
	public var copyHandler:((LY_List.Consumable?)->Void)?
	public var deleteHandler:((LY_List.Consumable?)->Void)?
	public var quantityHandler:((LY_List.Consumable?)->Void)?
	public override var consumable: LY_List.Consumable? {
		
		didSet {
			
			quantityStepper.consumable = consumable
		}
	}
	private lazy var quantityStepper:LY_List_Custom_Consumable_Stepper = {
		
		$0.handler = { [weak self] consumable in
			
			self?.quantityLabel.text = self?.consumable?.readableQuantity
			self?.quantityHandler?(self?.consumable)
		}
		return $0
		
	}(LY_List_Custom_Consumable_Stepper())
	private lazy var copyButton:LY_Button = {
		
		$0.style = .transparent
		$0.image = UIImage(systemName: "doc.on.doc")?.applyingSymbolConfiguration(.init(scale: .medium))
		$0.configuration?.baseForegroundColor =  Colors.Content.Text.withAlphaComponent(0.5)
		$0.configuration?.contentInsets = .zero
		$0.snp.makeConstraints { make in
			make.size.equalTo(UI.Margins)
		}
		return $0
		
	}(LY_Button() { [weak self] _ in
		
		self?.copy()
	})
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
			
			if LY_User.current?.isAdmin ?? false {
				
				children.append(UIAction(title: String(key: "consumable.rename.action"), image: UIImage(systemName: "textformat")) { [weak self] action in
					
					self?.rename()
				})
			}
			
			children.append(UIAction(title: String(key: "consumable.copy.action"), image: UIImage(systemName: "doc.on.doc")) { [weak self] action in
				
				self?.copy()
			})
			
			if LY_User.current?.isAdmin ?? false {
				
				children.append(UIAction(title: String(key: "consumable.delete.action"), image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] action in
					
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
				
				let deleteContextualAction:UIContextualAction = .init(style: .destructive, title: String(key: "consumable.delete.action")) { [weak self] _, _, completion in
					
					self?.delete()
					completion(true)
				}
				deleteContextualAction.image = UIImage(systemName: "trash")
				deleteContextualAction.backgroundColor = Colors.Button.Delete.Background
				actionsArray.append(deleteContextualAction)
			}
			
			let copyContextualAction:UIContextualAction = .init(style: .destructive, title: String(key: "consumable.copy.action")) { [weak self] _, _, completion in
				
				self?.copy()
				completion(true)
			}
			copyContextualAction.image = UIImage(systemName: "doc.on.doc")
			copyContextualAction.backgroundColor = Colors.Tertiary
			actionsArray.append(copyContextualAction)
			
			if LY_User.current?.isAdmin ?? false {
				
				let renameContextualAction:UIContextualAction = .init(style: .destructive, title: String(key: "consumable.rename.action")) { [weak self] _, _, completion in
					
					self?.rename()
					completion(true)
				}
				renameContextualAction.image = UIImage(systemName: "textformat")
				renameContextualAction.backgroundColor = Colors.Secondary
				actionsArray.append(renameContextualAction)
			}
			
			let actionsConfiguration:UISwipeActionsConfiguration = .init(actions: actionsArray)
			actionsConfiguration.performsFirstActionWithFullSwipe = true
			return actionsConfiguration
		}
	}
	
	public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
		
		super.init(style: style, reuseIdentifier: reuseIdentifier)
		
		containerStackView.addArrangedSubview(copyButton)
		
		if LY_User.current?.isAdmin ?? false {
			
			containerStackView.addArrangedSubview(quantityStepper)
			containerStackView.addArrangedSubview(editButton)
			containerStackView.snp.makeConstraints { make in
				make.height.greaterThanOrEqualTo(quantityStepper)
			}
		}
	}
	
	required init?(coder aDecoder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		if LY_User.current?.isAdmin ?? false {
			
			UIView.animate {
				
				self.quantityLabel.isHidden = editing
				self.quantityLabel.alpha = self.quantityLabel.isHidden ? 0.0 : 1.0
				self.quantityLabel.superview?.layoutIfNeeded()
				
				self.quantityStepper.isHidden = !editing
				self.quantityStepper.alpha = self.quantityStepper.isHidden ? 0.0 : 1.0
				self.quantityStepper.superview?.layoutIfNeeded()
				
				self.copyButton.isHidden = editing
				self.copyButton.alpha = self.copyButton.isHidden ? 0.0 : 1.0
				self.copyButton.superview?.layoutIfNeeded()
				
				self.editButton.isHidden = !editing
				self.editButton.alpha = self.editButton.isHidden ? 0.0 : 1.0
				self.editButton.superview?.layoutIfNeeded()
			}
		}
	}
	
	private func copy() {
		
		copyHandler?(consumable)
	}
	
	private func delete() {
		
		deleteHandler?(consumable)
	}
	
	private func rename() {
		
		renameHandler?(consumable)
	}
}
