//
//  LY_Lists_Custom_Detail_Description_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 05/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Custom_Detail_Description_ViewController : LY_Lists_Detail_Description_ViewController {
	
	public override var list: LY_List? {
		
		didSet {
			
			let isLocked = list?.isLocked ?? false
			
			addPictureButton.isHidden = isLocked
			label.isHidden = !isLocked
			textView.isHidden = isLocked
			personsStackView.isEditing = !isLocked
			
			var rightBarButtonItems:[UIBarButtonItem] = [
				
				.init(customView: fontSizeStepper)
			]
			
			if !isLocked {
				
				rightBarButtonItems.append(.init(systemItem: .save, primaryAction: .init(handler: { [weak self] _ in
					
					self?.textView.resignFirstResponder()
					
					let alertController:LY_Alert_Controller = .presentLoading()
					
					self?.update({ error in
						
						self?.setDescription()
						
						alertController.close {
							
							if let error = error {
								
								LY_Alert_Controller.present(error)
							}
						}
					})
				})))
			}
			
			navigationItem.rightBarButtonItems = rightBarButtonItems
		}
	}
	
	public override func update(_ completion: ((Error?) -> Void)?) {
	
		super.update { [weak self] _ in
			
			self?.list?.updateCustom(completion)
		}
	}
}
