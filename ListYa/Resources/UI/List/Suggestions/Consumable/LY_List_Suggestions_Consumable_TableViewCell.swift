//
//  LY_List_Suggestions_TableViewCell.swift
//  ListYa
//
//  Created by BLIN Michael on 11/05/2023.
//

import Foundation
import UIKit

public class LY_List_Suggestions_Consumable_TableViewCell : LY_List_Consumable_TableViewCell {
	
	public var copyHandler:((LY_List.Consumable?)->Void)?
	public var deleteHandler:((LY_List.Consumable?)->Void)?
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
	public var menu:UIMenu? {
		
		get{
			
			var children:[UIMenuElement] = .init()
			
			children.append(UIAction(title: String(key: "consumable.copy.action"), image: UIImage(systemName: "doc.on.doc")) { [weak self] action in
				
				self?.copy()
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
			
			let copyContextualAction:UIContextualAction = .init(style: .destructive, title: String(key: "consumable.copy.action")) { [weak self] _, _, completion in
				
				self?.copy()
				completion(true)
			}
			copyContextualAction.image = UIImage(systemName: "doc.on.doc")
			copyContextualAction.backgroundColor = Colors.Tertiary
			actionsArray.append(copyContextualAction)
			
			let actionsConfiguration:UISwipeActionsConfiguration = .init(actions: actionsArray)
			actionsConfiguration.performsFirstActionWithFullSwipe = false
			
			return actionsConfiguration
		}
	}
	
	public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
		
		super.init(style: style, reuseIdentifier: reuseIdentifier)
		
		containerStackView.addArrangedSubview(copyButton)
	}
	
	required init?(coder aDecoder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	private func copy() {
		
		copyHandler?(consumable)
	}
	
	private func delete() {
		
		deleteHandler?(consumable)
	}
}
