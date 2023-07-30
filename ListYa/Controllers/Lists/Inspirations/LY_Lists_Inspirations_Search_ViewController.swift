//
//  LY_Lists_Inspirations_Search_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 25/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Inspirations_Search_ViewController : LY_Lists_Search_ViewController {
	
	public override func loadView() {
		
		super.loadView()
		
		tableView.register(LY_List_Inspiration_TableViewCell.self, forCellReuseIdentifier: LY_List_Inspiration_TableViewCell.identifier)
	}
	
	public override func launchRequest() {
		
		super.launchRequest()
		
		LY_List.getAllInspirations(closure)
	}
}

extension LY_Lists_Inspirations_Search_ViewController {
	
	public override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		let cell = tableView.dequeueReusableCell(withIdentifier: LY_List_Inspiration_TableViewCell.identifier, for: indexPath) as! LY_List_Inspiration_TableViewCell
		cell.list = lists?[indexPath.row]
		cell.favoriteHandler = { [weak self] in
			
			self?.tableView.reloadRows(at: [indexPath], with: .fade)
		}
		return cell
	}
	
	public override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		
		super.tableView(tableView, didSelectRowAt: indexPath)
		
		LY_UrlScheme.manage(category: UNNotificationCategory.Category.Inspirations.rawValue, userInfo: ["id":lists?[indexPath.row].id ?? ""])
	}
}
