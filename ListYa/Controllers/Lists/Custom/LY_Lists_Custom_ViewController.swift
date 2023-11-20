//
//  LY_Lists_Custom_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 17/03/2023.
//

import UIKit
import FirebaseFirestore

public class LY_Lists_Custom_ViewController: LY_Lists_ViewController {

	private enum Sections : Int, CaseIterable {
		
		case Pinned = 0
		case Unchecked = 1
		case Checked = 2
		
		public var name:String? {
			
			switch self {
				
			case .Pinned:
				return nil
			case .Unchecked:
				return String(key: "lists.title.unchecked")
			case .Checked:
				return String(key: "lists.title.checked")
			}
		}
	}
	public override var lists:[LY_List]? {
		
		didSet {
				
			view.dismissPlaceholder()
			
			let state = !(lists?.isEmpty ?? true)
			
			placeholderView.isHidden = state
			stackView.isHidden = !state
			
			tableView.headerView = nil
			
			if !(LY_List.Consumable.mostUsed?.isEmpty ?? true) {
				
				tableView.headerView = tipSuggestionsView
			}
			else if state && !tipPinView.state && lists?.pinned?.isEmpty ?? true {
				
				tableView.headerView = tipPinView
			}
			
			navigationItem.rightBarButtonItems = [searchBarButtonItem, state ? editButtonItem : nil, .init(title: String(key: "lists.custom.sort.button"), menu: UIMenu(title: String(key: "lists.inspirations.sort.title"), children: [
				
				UIAction(title: String(key: "lists.custom.sort.creationDate"), image: UIImage(systemName: "calendar.badge.plus"), handler: { [weak self] _ in
					
					self?.lists = self?.lists?.sorted(by: { $0.creationDate > $1.creationDate })
				}),
				UIAction(title: String(key: "lists.custom.sort.modificationDate"), image: UIImage(systemName: "calendar.badge.clock"), handler: { [weak self] _ in
					
					self?.lists = self?.lists?.sorted(by: { $0.modificationDate > $1.modificationDate })
				}),
				UIAction(title: String(key: "lists.custom.sort.name"), image: UIImage(systemName: "textformat"), handler: { [weak self] _ in
					
					self?.lists = self?.lists?.sorted(by: { $0.name ?? "" < $1.name ?? "" })
				}),
				UIAction(title: String(key: "lists.custom.sort.consumables"), image: UIImage(systemName: "list.bullet"), handler: { [weak self] _ in
					
					self?.lists = self?.lists?.sorted(by: { $0.consumables.count > $1.consumables.count })
				})
				
			]))].compactMap({ $0 })
		}
	}
	private lazy var tipPinView:LY_List_Custom_Pin_Tip_View = .init()
	private lazy var tipSuggestionsView:LY_List_Custom_Suggestions_Tip_View = {
		
		$0.addGestureRecognizer(UITapGestureRecognizer() { [weak self] _ in
			
			self?.navigationController?.pushViewController(LY_Lists_Suggestions_Detail_ViewController(), animated: true)
		})
		return $0
		
	}(LY_List_Custom_Suggestions_Tip_View())
	private lazy var bannerView = LY_Ads.shared.presentBanner(LY_Ads.Identifiers.Banner.CustomList, self)
	
	public override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
		
		super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
		
		tabBarItem = .init(title: String(key: "tabBar.lists"), image: UIImage(systemName: "list.bullet.rectangle.portrait"), tag: LY_TabBarController.Indexes.Lists.rawValue)
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func loadView() {
		
		super.loadView()
		
		navigationItem.title = String(key: "lists.title")
		
		tableView.register(LY_List_Custom_TableViewCell.self, forCellReuseIdentifier: LY_List_Custom_TableViewCell.identifier)
		
		placeholderView.title = nil
		placeholderView.image = UIImage(named: "placeholder_lists")
		placeholderView.addLabel(String(key: "lists.placeholder.label"))
		placeholderView.addButton(String(key: "lists.create.button")) { [weak self] _ in
			
			self?.create()
		}
		
		let buttonsView:UIView = .init()
		buttonsView.backgroundColor = Colors.Background.View
		buttonsView.addLine(position: .top)
		stackView.addArrangedSubview(buttonsView)
		
		let button:LY_Button = .init(String(key: "lists.create.button")) { [weak self] _ in
			
			self?.create()
		}
		buttonsView.addSubview(button)
		button.snp.makeConstraints { make in
			make.top.left.right.equalToSuperview().inset(UI.Margins)
			make.bottom.equalTo(buttonsView.safeAreaLayoutGuide).inset(UI.Margins)
		}
		
		if let bannerView = bannerView {
			
			stackView.addArrangedSubview(bannerView)
		}
		
		NotificationCenter.add(.updateLists) { [weak self] _ in
			
			self?.launchRequest()
		}
		
		LY_List.listenShared { [weak self] in
			
			self?.launchRequest()
		}
		
		NotificationCenter.add(.updateInAppPurchaseRemoveAds) { [weak self] _ in
			
			self?.updateBannerView()
		}
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		updateBannerView()
	}
	
	public override func viewWillDisappear(_ animated: Bool) {
		
		super.viewWillDisappear(animated)
		
		isEditing = false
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
	}
	
	public override func launchRequest() {
		
		isEditing = false
		view.showPlaceholder(.Loading)
		
		LY_List.getAllCustom { [weak self] lists, error in
			
			self?.view.dismissPlaceholder()
			
			if let error = error {
				
				self?.view.showPlaceholder(.Error,error) { [weak self] _ in
					
					self?.view.dismissPlaceholder()
					self?.launchRequest()
				}
			}
			else {
				
				self?.lists = lists
			}
		}
	}
	
	private func create() {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = String(key: "list.alert.create.title")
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
		emojiButton.title = String.randomEmoji
		emojiButton.configuration?.contentInsets = .init(top: 0, leading: UI.Margins, bottom: 0, trailing: 0)
		
		let colorWheel:UIColorWell = .init()
		colorWheel.selectedColor = UIColor.random
		
		let colorWheelView:UIView = .init()
		colorWheelView.addSubview(colorWheel)
		colorWheel.snp.makeConstraints { make in
			make.top.bottom.left.equalToSuperview()
			make.right.equalToSuperview().inset(UI.Margins)
		}
		
		let textField:LY_TextField = .init()
		textField.placeholder = String(key: "list.alert.create.textField.placeholder")
		textField.isMandatory = true
		textField.leftView = emojiButton
		textField.leftViewMode = .always
		textField.rightView = colorWheelView
		textField.rightViewMode = .always
		alertController.add(textField)
		
		let button:LY_Button = .init(String(key: "list.alert.create.button")) { [weak self] button in
			
			let list:LY_List = .init()
			list.emoji = emojiButton.title
			list.color = colorWheel.selectedColor?.hexString
			list.name = textField.text
			list.isOwner = true
			
			button?.isLoading = true
			
			list.saveCustom { [weak self] error in
				
				button?.isLoading = false
				
				alertController.close { [weak self] in
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						LY_AlertView.present(title: String(key: "list.alert.create.success.alert"), preset: .done)
						
						self?.launchRequest()
						
						let viewController:LY_Lists_Custom_Detail_ViewController = .init()
						viewController.list = list
						self?.navigationController?.pushViewController(viewController, animated: true)
						
						LY_Authorizations.shared.askIfNeeded(.notifications, nil)
					}
				}
			}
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
	
	public override func search() {
		
		super.search()
		
		UI.MainController.present(LY_NavigationController(rootViewController: LY_Lists_Custom_Search_ViewController()), animated: true)
	}
}

extension LY_Lists_Custom_ViewController {
	
	public func numberOfSections(in tableView: UITableView) -> Int {
		
		return Sections.allCases.count
	}
	
	public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
		
		if (section == Sections.Unchecked.rawValue && !(lists?.unchecked?.isEmpty ?? true)) ||
			(section == Sections.Checked.rawValue && !(lists?.checked?.isEmpty ?? true)) {
			
			let view:LY_TableViewHeaderView = .init(reuseIdentifier: LY_TableViewHeaderView.identifier)
			view.label.text = Sections(rawValue: section)?.name
			return view
		}
		
		return nil
	}
	
	public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
		
		if (section == Sections.Unchecked.rawValue && !(lists?.unchecked?.isEmpty ?? true)) ||
			(section == Sections.Checked.rawValue && !(lists?.checked?.isEmpty ?? true)) {
			
			return UITableView.automaticDimension
		}
		
		return 0.0
	}
	
	public override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		
		if section == Sections.Pinned.rawValue {
			
			return lists?.pinned?.count ?? 0
		}
		else if section == Sections.Unchecked.rawValue {
			
			return lists?.unchecked?.count ?? 0
		}
		else if section == Sections.Checked.rawValue {
			
			return lists?.checked?.count ?? 0
		}
		
		return 0
	}
	
	public override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		let cell = tableView.dequeueReusableCell(withIdentifier: LY_List_Custom_TableViewCell.identifier, for: indexPath) as! LY_List_Custom_TableViewCell
		
		if indexPath.section == Sections.Pinned.rawValue {
			
			cell.list = lists?.pinned?[indexPath.row]
		}
		else if indexPath.section == Sections.Unchecked.rawValue {
			
			cell.list = lists?.unchecked?[indexPath.row]
		}
		else if indexPath.section == Sections.Checked.rawValue {
			
			cell.list = lists?.checked?[indexPath.row]
		}
		
		return cell
	}
	
	public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		
		tableView.deselectRow(at: indexPath, animated: true)
		
		let viewController:LY_Lists_Custom_Detail_ViewController = .init()
		
		if indexPath.section == Sections.Pinned.rawValue {
			
			viewController.list = lists?.pinned?[indexPath.row]
		}
		else if indexPath.section == Sections.Unchecked.rawValue {
			
			viewController.list = lists?.unchecked?[indexPath.row]
		}
		else if indexPath.section == Sections.Checked.rawValue {
			
			viewController.list = lists?.checked?[indexPath.row]
		}
		
		navigationController?.pushViewController(viewController, animated: true)
	}
	
	public func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
		
		return UIContextMenuConfiguration.init(identifier: indexPath as NSIndexPath, previewProvider: { () -> UIViewController? in
			
			return nil
			
		}) { (suggestedActions) -> UIMenu? in
			
			let cell = tableView.cellForRow(at: indexPath) as? LY_List_Custom_TableViewCell
			return cell?.menu
		}
	}
	
	public func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		
		let cell = tableView.cellForRow(at: indexPath) as? LY_List_Custom_TableViewCell
		return cell?.leadingSwipeActionsConfiguration
	}
	
	public func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		
		let cell = tableView.cellForRow(at: indexPath) as? LY_List_Custom_TableViewCell
		return cell?.trailingSwipeActionsConfiguration
	}
}
