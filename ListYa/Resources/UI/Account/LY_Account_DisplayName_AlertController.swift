//
//  LY_Account_DisplayName_AlertController.swift
//  ListYa
//
//  Created by BLIN Michael on 22/05/2023.
//

import Foundation
import UIKit

public class LY_Account_DisplayName_AlertController : LY_Alert_Controller {
	
	public override func loadView() {
		
		super.loadView()
		
		backgroundView.isUserInteractionEnabled = false
		title = String(key: "account.displayName.alert.title")
		add(String(key: "account.displayName.alert.label"))
		
		let textField:LY_TextField = .init()
		textField.placeholder = String(key: "account.displayName.alert.placeholder")
		add(textField)
		
		let button = addButton(title: String(key: "account.displayName.alert.button")) { [weak self] button in
			
			button?.isLoading = true
			
			LY_User.update(displayName: textField.text) { error in
				
				button?.isLoading = false
				
				self?.close() {
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						LY_AlertView.present(title: String(key: "account.displayName.alert.success"), preset: .done)
					}
				}
			}
		}
		button.isEnabled = false
		
		textField.changeHandler = { textField in
			
			button.isEnabled = textField?.text?.isValidDisplayName ?? false
		}
	}
}
