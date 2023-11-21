//
//  LY_Lists_Inspirations_Detail_Description_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 05/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Inspirations_Detail_Description_ViewController : LY_Lists_Detail_Description_ViewController {
	
	public override var list: LY_List? {
		
		didSet {
			
			updateNavigationBarButtonItems()
			
			addPictureButton.isHidden = true
			label.isHidden = false
			textView.isHidden = true
		}
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		updateNavigationBarButtonItems()
		
		if !isEditing {
			
			textView.resignFirstResponder()
			navigationItem.rightBarButtonItems?.forEach({ $0.isEnabled = false })
			addPictureButton.isLoading = true
			
			update({ [weak self] error in
				
				self?.navigationItem.rightBarButtonItems?.forEach({ $0.isEnabled = true })
				self?.addPictureButton.isLoading = false
				self?.setDescription()
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
			})
		}
		
		if !editing {
			
			textView.resignFirstResponder()
		}
		
		addPictureButton.isHidden = !editing
		label.isHidden = editing
		textView.isHidden = !editing
	}
	
	private func updateNavigationBarButtonItems() {
		
		var rightBarButtonItems:[UIBarButtonItem] = [
			
			.init(customView: fontSizeStepper)
		]
		
		if LY_User.current?.isAdmin ?? false {
			
			rightBarButtonItems.append(editButtonItem)
		}
		
		navigationItem.rightBarButtonItems = rightBarButtonItems
	}
	
	public override func update(_ completion: ((Error?) -> Void)?) {
	
		super.update { [weak self] _ in
			
			self?.list?.updateInspirations(completion)
		}
	}
}
