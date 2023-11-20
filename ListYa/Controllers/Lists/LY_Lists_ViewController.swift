//
//  LY_Lists_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 11/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_ViewController : LY_ViewController {
	
	public var lists:[LY_List]? {
		
		didSet {
			
			let state = !(lists?.isEmpty ?? true)
			placeholderView.isHidden = state
			
			if !state {
				
				view.showPlaceholder(.Empty)
			}
			
			tableView.reloadData()
		}
	}
	public lazy var searchBarButtonItem:UIBarButtonItem = .init(systemItem: .search, primaryAction: .init(handler: { [weak self] _ in
		
		self?.search()
	}))
	public lazy var stackView:UIStackView = {
		
		$0.axis = .vertical
		return $0
		
	}(UIStackView(arrangedSubviews: [tableView]))
	public lazy var tableView:LY_TableView = {
		
		$0.register(LY_List_TableViewCell.self, forCellReuseIdentifier: LY_List_TableViewCell.identifier)
		$0.dataSource = self
		$0.delegate = self
		$0.separatorInset = .zero
		return $0
		
	}(LY_TableView())
	
	public override func loadView() {
		
		super.loadView()
		
		navigationItem.rightBarButtonItem = searchBarButtonItem
		
		view.insertSubview(stackView, at: 0)
		stackView.snp.makeConstraints { make in
			make.top.right.left.equalTo(view.safeAreaLayoutGuide)
			make.bottom.equalToSuperview()
		}
		
		LY_List.listen { [weak self] in
			
			self?.launchRequest()
		}
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		launchRequest()
	}
	
	public func launchRequest() {
		
	}
	
	public func search() {
		
	}
}

extension LY_Lists_ViewController : UITableViewDelegate, UITableViewDataSource {
	
	public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		
		return lists?.count ?? 0
	}
	
	public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		let cell = tableView.dequeueReusableCell(withIdentifier: LY_List_TableViewCell.identifier, for: indexPath) as! LY_List_TableViewCell
		cell.list = lists?[indexPath.row]
		return cell
	}
	
	public func tableView(_ tableView: UITableView, willPerformPreviewActionForMenuWith configuration: UIContextMenuConfiguration, animator: UIContextMenuInteractionCommitAnimating) {
		
		guard let indexPath = configuration.identifier as? IndexPath else { return }
		
		animator.addCompletion {
			
			tableView.delegate?.tableView?(tableView, didSelectRowAt: indexPath)
		}
	}
}
