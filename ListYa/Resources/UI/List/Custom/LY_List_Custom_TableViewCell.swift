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
			
			progressView.backgroundColor = UIColor.black.withAlphaComponent(0.25)
			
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
				
				if list?.consumables.isEmpty ?? true {
					
					consumablesLabel.text = String(key: "list.completion.empty")
				}
				else {
					
					let count = list?.consumables.unchecked?.map({ $0.fullName }).count ?? 0
					consumablesLabel.text = String(key: "list.completion.label") + " \(Int(progress*100.0))% (\(count) " + String(key: count < 2 ? "list.unchecked.label.single" : "list.unchecked.label.multiple") + ")"
				}
			}
			else {
				
				consumablesLabel.text = String(key: "list.completion.completed")
			}
			
			consumablesLabel.isHidden = consumablesLabel.text?.isEmpty ?? true
			
			backgroundColor = pinState ? Colors.Primary.withAlphaComponent(0.1) : nil
			pinButton.image = UIImage(systemName: pinState ? "pin.slash" : "pin")?.applyingSymbolConfiguration(.init(scale: .small))
			pinButton.configuration?.baseForegroundColor =  Colors.Content.Text.withAlphaComponent(0.5)
			
			editButton.menu = menu
		}
	}
	private lazy var progressView:UIView = .init()
	public lazy var lockImageView:UIImageView = {
		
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
	public lazy var pinButton:LY_Button = {
		
		$0.style = .transparent
		$0.image = UIImage(systemName: "pin")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.configuration?.baseForegroundColor =  Colors.Content.Text.withAlphaComponent(0.5)
		$0.snp.makeConstraints { make in
			make.size.equalTo(1.5*UI.Margins)
		}
		return $0
		
	}(LY_Button(){ [weak self] _ in
		
		self?.list?.pin()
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
		
		return list?.menu
	}
	public var leadingSwipeActionsConfiguration:UISwipeActionsConfiguration {
		
		get {
			
			var actionsArray:[UIContextualAction] = .init()
			
			let pinState = list?.isPinned ?? false
			
			let pinContextualAction:UIContextualAction = .init(style: .normal, title: String(key: pinState ? "list.pin.off.action" : "list.pin.on.action")) { [weak self] _, _, completion in
				
				self?.list?.pin()
				
				completion(true)
			}
			pinContextualAction.image = UIImage(systemName: pinState ? "pin.slash" : "pin")
			pinContextualAction.backgroundColor = Colors.Primary
			actionsArray.append(pinContextualAction)
			
			if list?.isOwner ?? false {
				
				let isLocked = list?.isLocked ?? false
				
				let lockContextualAction:UIContextualAction = .init(style: .normal, title: String(key: isLocked ? "list.unlock.action" : "list.lock.action")) { [weak self] _, _, completion in
					
					self?.list?.lock()
					
					completion(true)
				}
				lockContextualAction.image = UIImage(systemName: isLocked ? "lock.open" : "lock")
				lockContextualAction.backgroundColor = .lightGray
				actionsArray.append(lockContextualAction)
				
				let renameContextualAction:UIContextualAction = .init(style: .normal, title: String(key: "list.rename.action")) { [weak self] _, _, completion in
					
					self?.list?.rename()
					
					completion(true)
				}
				renameContextualAction.image = UIImage(systemName: "textformat")
				renameContextualAction.backgroundColor = Colors.Tertiary
				actionsArray.append(renameContextualAction)
			}
			
			let actionsConfiguration:UISwipeActionsConfiguration = .init(actions: actionsArray)
			actionsConfiguration.performsFirstActionWithFullSwipe = true
			return actionsConfiguration
		}
	}
	public var trailingSwipeActionsConfiguration:UISwipeActionsConfiguration {
		
		get{
			
			var actionsArray:[UIContextualAction] = .init()
			
			let deleteContextualAction:UIContextualAction = .init(style: .destructive, title: String(key: "list.delete.action")) { [weak self] _, _, completion in
				
				self?.list?.delete()
				
				completion(true)
			}
			deleteContextualAction.image = UIImage(systemName: "trash")
			deleteContextualAction.backgroundColor = Colors.Button.Delete.Background
			actionsArray.append(deleteContextualAction)
			
			if list?.isOwner ?? false {
				
				let shareContextualAction:UIContextualAction = .init(style: .normal, title: String(key: "list.share.action")) { [weak self] _, _, completion in
					
					self?.list?.share()
					
					completion(true)
				}
				shareContextualAction.image = UIImage(systemName: "paperplane")
				shareContextualAction.backgroundColor = Colors.Secondary
				actionsArray.append(shareContextualAction)
			}
			
			let actionsConfiguration:UISwipeActionsConfiguration = .init(actions: actionsArray)
			actionsConfiguration.performsFirstActionWithFullSwipe = true
			return actionsConfiguration
		}
	}
	
	public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
		
		super.init(style: style, reuseIdentifier: reuseIdentifier)
		
		emojiView.insertSubview(progressView, aboveSubview: emojiLabel)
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
}
