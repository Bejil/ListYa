//
//  LY_Lists_Suggestions_Detail_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 19/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Suggestions_Detail_ViewController : LY_Lists_Detail_ViewController {
	
	public override var list: LY_List? {
		
		didSet {
			
			navigationItem.rightBarButtonItems = [list?.consumables.isEmpty ?? true ? nil : editButtonItem, sortBarButtonItem, exportBarButtonItem].compactMap({ $0 })
		}
	}
	private lazy var sortBarButtonItem:UIBarButtonItem = {
		
		let button:LY_Button = .init()
		button.style = .transparent
		button.showsMenuAsPrimaryAction = true
		button.menu = .init(children: [
			
			UIAction(title: String(key: "inspirations.sort.usageCount"), handler: { [weak self] _ in
				
				self?.list?.consumables = self?.list?.consumables.sorted(by: { $0.usageCount ?? 0 > $1.usageCount ?? 0 }) ?? []
				self?.tableView.reloadData()
			}),
			UIAction(title: String(key: "inspirations.sort.modificationDate"), handler: { [weak self] _ in
				
				self?.list?.consumables = self?.list?.consumables.sorted(by: { $0.modificationDate ?? $0.creationDate > $1.modificationDate ?? $1.creationDate }) ?? []
				self?.tableView.reloadData()
			}),
			UIAction(title: String(key: "inspirations.sort.alphabetical"), handler: { [weak self] _ in
				
				self?.list?.consumables = self?.list?.consumables.sorted(by: { $0.name?.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil) ?? "" < $1.name?.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil) ?? "" }) ?? []
				self?.tableView.reloadData()
			})
		])
		button.snp.removeConstraints()
		button.showTouchEffect = false
		button.image = UIImage(systemName: "arrow.up.arrow.down")?.applyingSymbolConfiguration(.init(scale: .small))
		button.configuration?.contentInsets = .init(horizontal: UI.Margins/2, vertical: UI.Margins/3)
		$0.customView = button
		return $0
		
	}(UIBarButtonItem())
	private lazy var exportBarButtonItem:UIBarButtonItem = {
		
		let button:LY_Button = .init() { [weak self] button in
			
			self?.export()
		}
		button.style = .transparent
		button.snp.removeConstraints()
		button.showTouchEffect = false
		button.image = UIImage(systemName: "arrow.up.square")?.applyingSymbolConfiguration(.init(scale: .small))
		button.configuration?.contentInsets = .init(horizontal: UI.Margins/2, vertical: UI.Margins/3)
		$0.customView = button
		return $0
		
	}(UIBarButtonItem())
	private lazy var selectAllButton:LY_Button = {
		
		$0.style = .tinted
		$0.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-3)
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins, vertical: UI.Margins/2)
		return $0
		
	}(LY_Button())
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
		
	}(UIStackView(arrangedSubviews: [selectAllButton,copyButton,deleteButton]))
	
	public override func loadView() {
		
		super.loadView()
		
		tableView.register(LY_List_Suggestions_Consumable_TableViewCell.self, forCellReuseIdentifier: LY_List_Suggestions_Consumable_TableViewCell.identifier)
		tableView.allowsSelection = false
		tableView.allowsMultipleSelectionDuringEditing = true
		
		let tableHeaderView:LY_List_Suggestions_Tip_View = .init()
		
		if !tableHeaderView.state {
			
			tableView.headerView = tableHeaderView
		}
		
		descriptionView.isHidden = true
		
		let addButton:LY_Button = .init(String(key: "inspirations.add.button")) { [weak self] button in
			
			button?.isLoading = true
			
			LY_List.getAllCustom { [weak self] lists, error in
				
				button?.isLoading = false
				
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
								
								self?.list?.consumables.compactMap({ $0 }).forEach({ consumable in
									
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
		addButton.titleFont = Fonts.Button.Title.withSize(Fonts.Size)
		buttonsStackView.addArrangedSubview(addButton)
		
		stackView.addArrangedSubview(editStackView)
		
		list = LY_List.suggestions
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		tableView.setEditing(editing, animated: true)
		updateEditButtons()
		
		UIView.animate {
			
			self.buttonsStackView.isHidden = editing
			self.buttonsStackView.alpha = self.buttonsStackView.isHidden ? 0.0 : 1.0
			self.buttonsStackView.superview?.layoutIfNeeded()
			
			self.editStackView.isHidden = !editing
			self.editStackView.alpha = self.editStackView.isHidden ? 0.0 : 1.0
			self.editStackView.superview?.layoutIfNeeded()
		}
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
		
		copyButton.isEnabled = false
		deleteButton.isEnabled = false
		
		if tableView.indexPathsForSelectedRows?.count ?? 0 != 0 {
			
			selectAllButton.isEnabled = true
			selectAllButton.title = String(key: "list.edit.selectNone.button") + " (\(tableView.indexPathsForSelectedRows?.count ?? 0))"
			selectAllButton.action = { [weak self] _ in
				
				self?.selectAll(false)
			}
			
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
	
	private func copy() {
		
		if let indexPaths = tableView.indexPathsForSelectedRows, !indexPaths.isEmpty {
			
			let consumables = indexPaths.compactMap({ (tableView.cellForRow(at:$0) as? LY_List_Custom_Consumable_TableViewCell)?.consumable })
			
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
			
			let consumables = indexes.compactMap({ list?.consumables[$0] })
			
			if indexPaths.count == indexes.count {
				
				let alertController:LY_Alert_Controller = .init()
				alertController.title = String(key: "alert.error.title")
				alertController.add(String(key: "consumable.alert.delete.label"))
				
				let button = alertController.addButton(title: String(key: "consumable.alert.delete.button")) { [weak self] button in
					
					alertController.close { [weak self] in
						
						self?.list?.consumables.remove(atOffsets: .init(indexes))
						LY_User.current?.consumables.removeAll(where: { consumables.contains($0) })
						
						self?.updateEditButtons()
						
						LY_User.current?.update({ error in
							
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

extension LY_Lists_Suggestions_Detail_ViewController {
	
	public override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		if let cell = super.tableView(tableView, cellForRowAt: indexPath) as? LY_List_Suggestions_Consumable_TableViewCell {
			
			cell.consumable = list?.consumables.filter({ $0.status?.rawValue ?? 0 == indexPath.section })[indexPath.row]
			cell.deleteHandler = { [weak self] consumable in
				
				if let consumable = consumable {
					
					let alertController:LY_Alert_Controller = .init()
					alertController.title = consumable.name
					alertController.add(String(key: "consumable.alert.delete.label"))
					
					let button = alertController.addButton(title: String(key: "consumable.alert.delete.button")) { [weak self] button in
						
						button?.isLoading = true
						
						LY_User.current?.consumables.removeAll(where: { $0 == consumable })
						self?.list?.consumables.removeAll(where: { $0 == consumable })
						
						LY_User.current?.update({ error in
							
							button?.isLoading = false
							
							alertController.close() { [weak self] in
								
								if let error = error {
									
									LY_Alert_Controller.present(error)
								}
								else {
									
									LY_AlertView.present(title: String(key: "consumable.alert.delete.success.alert"), preset: .done)
									
									self?.list = self?.list
								}
							}
						})
					}
					button.isDelete = true
					alertController.addCancelButton()
					alertController.present()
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
			
			return cell
		}
		
		return super.tableView(tableView, cellForRowAt: indexPath)
	}
	
	public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		
		updateEditButtons()
	}
	
	public func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
		
		updateEditButtons()
	}
	
	public func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
		
		return UIContextMenuConfiguration.init(identifier: indexPath as NSIndexPath, previewProvider: { () -> UIViewController? in
			
			return nil
			
		}) { (suggestedActions) -> UIMenu? in
			
			let cell = tableView.cellForRow(at: indexPath) as? LY_List_Suggestions_Consumable_TableViewCell
			return cell?.menu
		}
	}
	
	public func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		
		let cell = tableView.cellForRow(at: indexPath) as? LY_List_Suggestions_Consumable_TableViewCell
		return cell?.trailingSwipeActionsConfiguration
	}
}
