//
//  LY_Onboarding_SignUp_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 10/05/2023.
//

import Foundation
import UIKit

public class LY_Onboarding_SignUp_ViewController : LY_ViewController {
	
	public override func loadView() {
		
		super.loadView()
		
		let imageView:UIImageView = .init(image: UIImage(named: "view_background"))
		imageView.contentMode = .scaleAspectFill
		imageView.tintColor = Colors.Content.Text.withAlphaComponent(0.025)
		view.insertSubview(imageView, belowSubview: placeholderView)
		imageView.snp.makeConstraints { make in
			make.size.equalToSuperview()
		}
		
		navigationItem.title = String(key: "onboarding.signUp.title")
		
		placeholderView.isCentered = false
		placeholderView.title = String(key: "onboarding.signUp.title")
		placeholderView.image = UIImage(named: "placeholder_welcome")
		placeholderView.addLabel(String(key: "onboarding.signUp.label"))
		
		let emailTextField:LY_TextField = .init()
		emailTextField.isMandatory = true
		emailTextField.type = .email
		emailTextField.placeholder = String(key: "onboarding.signUp.email.placeholder")
		placeholderView.contentStackView.addArrangedSubview(emailTextField)
		
		let passwordTextField:LY_TextField = .init()
		passwordTextField.isMandatory = true
		passwordTextField.type = .password
		passwordTextField.placeholder = String(key: "onboarding.signUp.password.placeholder")
		placeholderView.contentStackView.addArrangedSubview(passwordTextField)
		
		let passwordValidationStackView:LY_Account_PasswordValidation_StackView = .init()
		placeholderView.contentStackView.addArrangedSubview(passwordValidationStackView)
		
		let button = placeholderView.addButton(String(key: "onboarding.signUp.button")) { button in
			
			button?.isLoading = true
			
			LY_Account.shared.createUser(with: emailTextField.text, and: passwordTextField.text) { error in
				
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
			
			passwordValidationStackView.password = passwordTextField.text
			validationClosure()
		}
		
		placeholderView.contentStackView.addArrangedSubview(LY_Account_Social_StackView())
	}
}
