//
//  LY_Lists_Inspirations_Favorites_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 17/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Inspirations_Favorites_ViewController : LY_Lists_Inspirations_ViewController {
	
	public override var lists: [LY_List]? {
		
		didSet {
			
			tableView.headerView = nil
		}
	}
	
	public override func loadView() {
		
		super.loadView()
		
		isModal = true
		
		navigationItem.title = String(key: "lists.inspirations.favorites.title")
	}
	
	override public func launchRequest() {
		
		view.showPlaceholder(.Loading)
		
		LY_List.getAllInspirationsFavorites { [weak self] inspirations, error in
			
			self?.view.dismissPlaceholder()
			
			if let error = error {
				
				self?.view.showPlaceholder(.Error,error) { [weak self] _ in
					
					self?.view.dismissPlaceholder()
					self?.launchRequest()
				}
			}
			else {
				
				self?.lists = inspirations
			}
		}
	}
}

extension LY_Lists_Inspirations_Favorites_ViewController {
	
	public override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		if let cell = super.tableView(tableView, cellForRowAt: indexPath) as? LY_List_Inspiration_TableViewCell {
			
			cell.favoriteHandler = {
				
				NotificationCenter.post(.updateListsInspirationsFavorites)
			}
			return cell
		}
		
		return super.tableView(tableView, cellForRowAt: indexPath)
	}
}
