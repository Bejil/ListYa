//
//  LY_Onboarding_SignIn_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 10/05/2023.
//

import Foundation
import UIKit

public class LY_Onboarding_SignIn_ViewController : LY_ViewController {
	
	public override func loadView() {
		
		super.loadView()
		
		let imageView:UIImageView = .init(image: UIImage(named: "view_background"))
		imageView.contentMode = .scaleAspectFill
		imageView.tintColor = Colors.Content.Text.withAlphaComponent(0.025)
		view.insertSubview(imageView, belowSubview: placeholderView)
		imageView.snp.makeConstraints { make in
			make.size.equalToSuperview()
		}
		
		navigationItem.title = String(key: "onboarding.signIn.title")
		
		placeholderView.isCentered = false
		placeholderView.title = String(key: "onboarding.signIn.title")
		placeholderView.image = UIImage(named: "placeholder_welcome")
		placeholderView.addLabel(String(key: "onboarding.signIn.label"))
		
		let emailTextField:LY_TextField = .init()
		emailTextField.isMandatory = true
		emailTextField.type = .email
		emailTextField.placeholder = String(key: "onboarding.signIn.email.placeholder")
		placeholderView.contentStackView.addArrangedSubview(emailTextField)
		
		let passwordTextField:LY_TextField = .init()
		passwordTextField.isMandatory = true
		passwordTextField.type = .password
		passwordTextField.placeholder = String(key: "onboarding.signIn.password.placeholder")
		placeholderView.contentStackView.addArrangedSubview(passwordTextField)
		placeholderView.contentStackView.setCustomSpacing(placeholderView.contentStackView.spacing/2, after: passwordTextField)
		
		let resetPasswordButton:LY_Button = .init(String(key: "onboarding.signIn.password.reset.button")) { _ in
			
			let alertController:LY_Alert_Controller = .init()
			alertController.title = String(key: "onboarding.signIn.password.reset.alert.title")
			alertController.add(String(key: "onboarding.signIn.password.reset.alert.content"))
			
			let resetEmailTextField:LY_TextField = .init()
			resetEmailTextField.isMandatory = true
			resetEmailTextField.type = .email
			resetEmailTextField.placeholder = String(key: "onboarding.signIn.password.reset.alert.email.placeholder")
			resetEmailTextField.text = emailTextField.text
			alertController.add(resetEmailTextField)
			
			let button = alertController.addButton(title: String(key: "onboarding.signIn.password.reset.alert.button")) { button in
				
				button?.isLoading = true
				
				LY_Account.shared.sendPasswordReset(for: resetEmailTextField.text) { error in
					
					button?.isLoading = false
					
					alertController.close() {
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
						}
						else {
							
							LY_AlertView.present(title: String(key: "onboarding.signIn.password.reset.alert.success"), preset: .done)
						}
					}
				}
			}
			button.isEnabled = emailTextField.text?.isValidEmail ?? false
			
			resetEmailTextField.changeHandler = { _ in
				
				button.isEnabled = resetEmailTextField.text?.isValidEmail ?? false
			}
			
			alertController.addCancelButton()
			alertController.present()
		}
		resetPasswordButton.snp.removeConstraints()
		resetPasswordButton.style = .transparent
		resetPasswordButton.configuration?.contentInsets = .zero
		resetPasswordButton.titleFont = Fonts.Button.Title.withSize(Fonts.Size-4)
		resetPasswordButton.configuration?.titleAlignment = .trailing
		placeholderView.contentStackView.addArrangedSubview(resetPasswordButton)
		
		let button = placeholderView.addButton(String(key: "onboarding.signIn.button")) { button in
			
			button?.isLoading = true
			
			LY_Account.shared.signIn(with: emailTextField.text, and: passwordTextField.text) { error in
				
				button?.isLoading = false
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					LY_AlertView.present(title: String(key: "onboarding.signIn.success.alert"), preset: .done)
				}
			}
		}
		button.isEnabled = false
		
		let validationClosure:(()->Void) = {
			
			button.isEnabled = (emailTextField.text?.isValidEmail) ?? false && (passwordTextField.text?.isValidPassword ?? false)
		}
		
		emailTextField.changeHandler = { _ in
			
			validationClosure()
		}
		
		passwordTextField.changeHandler = { _ in
			
			validationClosure()
		}
		
		placeholderView.contentStackView.addArrangedSubview(LY_Account_Social_StackView())
	}
}
