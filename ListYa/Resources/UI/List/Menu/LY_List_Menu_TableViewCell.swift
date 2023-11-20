//
//  LY_List_Menu_TableViewCell.swift
//  ListYa
//
//  Created by BLIN Michael on 06/11/2023.
//

import Foundation
import UIKit

public class LY_List_Menu_TableViewCell : LY_List_TableViewCell {
	
	public override class var identifier: String {
		
		return "menuTableViewCellIdentifier"
	}
	public var menu: UIMenu? {
		
		return .init(children: [
			
			UIAction(title: String(key: "menu.settings.program.update"), image: UIImage(systemName: "calendar.badge.clock"), handler: { [weak self] _ in
				
				self?.updateHandler?()
			}),
			UIAction(title: String(key: "menu.settings.program.delete"), image: UIImage(systemName: "calendar.badge.minus"), attributes: .destructive, handler: { [weak self] _ in
				
				self?.deleteHandler?()
			})
		])
	}
	public var trailingSwipeActionsConfiguration: UISwipeActionsConfiguration {
		
		var actionsArray:[UIContextualAction] = .init()
		
		let scheduleDeleteContextualAction:UIContextualAction = .init(style: .destructive, title: String(key:"menu.settings.program.delete")) { [weak self] _, _, completion in
			
			self?.deleteHandler?()
			
			completion(true)
		}
		scheduleDeleteContextualAction.image = UIImage(systemName: "calendar.badge.minus")
		scheduleDeleteContextualAction.backgroundColor = Colors.Button.Delete.Background
		actionsArray.append(scheduleDeleteContextualAction)
		
		let scheduleUpdateContextualAction:UIContextualAction = .init(style: .normal, title: String(key:"menu.settings.program.update")) { [weak self] _, _, completion in
			
			self?.updateHandler?()
			
			completion(true)
		}
		scheduleUpdateContextualAction.image = UIImage(systemName: "calendar.badge.clock")
		scheduleUpdateContextualAction.backgroundColor = Colors.Secondary
		actionsArray.append(scheduleUpdateContextualAction)
		
		let actionsConfiguration:UISwipeActionsConfiguration = .init(actions: actionsArray)
		actionsConfiguration.performsFirstActionWithFullSwipe = true
		return actionsConfiguration
	}
	public var deleteHandler:(()->Void)?
	public var updateHandler:(()->Void)?
}
