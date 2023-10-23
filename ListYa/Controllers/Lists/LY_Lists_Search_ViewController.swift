//
//  LY_Lists_Search_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 25/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Search_ViewController : LY_Lists_ViewController {
	
	public override var lists: [LY_List]? {
		
		didSet {
			
			view.dismissPlaceholder()
			tableView.dismissPlaceholder()
			
			if lists?.isEmpty ?? true {
				
				let placeholder = tableView.showPlaceholder(.Empty)
				placeholder.backgroundColor = .clear
			}
		}
	}
	public var closure:(([LY_List]?,Error?)->Void)?
	private lazy var searchTextField:LY_TextField = {
		
		$0.placeholder = String(key: "search.textField.placeholder")
		$0.changeHandler = { [weak self] textField in
			
			self?.launchRequest()
		}
		return $0
		
	}(LY_TextField())
	
	public override func loadView() {
		
		super.loadView()
		
		isModal = true
		
		navigationItem.title = String(key: "search.title")
		navigationItem.rightBarButtonItem = nil
		
		placeholderView.removeFromSuperview()
		
		let searchView:UIView = .init()
		searchView.addSubview(searchTextField)
		searchTextField.snp.makeConstraints { make in
			make.edges.equalToSuperview().inset(UI.Margins)
		}
		
		tableView.headerView = searchView
		view.addSubview(tableView)
		tableView.snp.makeConstraints { make in
			make.edges.equalTo(view.safeAreaLayoutGuide)
		}
		
		closure = { [weak self] lists, error in
			
			self?.searchTextField.rightView = nil
			
			if let error = error {
				
				self?.view.showPlaceholder(.Error,error) { [weak self] _ in
					
					self?.view.dismissPlaceholder()
					self?.launchRequest()
				}
			}
			else {
				
				if let text = self?.searchTextField.text, !text.isEmpty {
					
					self?.lists = lists?.filter({
						
						$0.name?.folding(options: .diacriticInsensitive, locale: nil).localizedCaseInsensitiveContains(text.folding(options: .diacriticInsensitive, locale: nil)) ?? false ||
						$0.consumables.contains(where:{
							
							$0.name?.folding(options: .diacriticInsensitive, locale: nil).localizedCaseInsensitiveContains(text.folding(options: .diacriticInsensitive, locale: nil)) ?? false
						})
					})
				}
				else {
					
					self?.lists = lists
				}
			}
		}
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		searchTextField.becomeFirstResponder()
	}
	
	public override func launchRequest() {
		
		searchTextField.isLoading = true
	}
}

extension LY_Lists_Search_ViewController {
	
	public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		
		tableView.deselectRow(at: indexPath, animated: true)
	}
}
