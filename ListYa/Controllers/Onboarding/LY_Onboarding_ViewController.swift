//
//  LY_Onboarding_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 20/03/2023.
//

import Foundation
import UIKit

public class LY_Onboarding_ViewController : LY_ViewController {
	
	public override func loadView() {
		
		super.loadView()
		
		navigationItem.title = String(key: "onboarding.placeholder.title")
		
		let imageView:UIImageView = .init(image: UIImage(named: "view_background"))
		imageView.contentMode = .scaleAspectFill
		imageView.tintColor = Colors.Content.Text.withAlphaComponent(0.025)
		view.insertSubview(imageView, belowSubview: placeholderView)
		imageView.snp.makeConstraints { make in
			make.size.equalToSuperview()
		}
		
		placeholderView.title = String(key: "onboarding.placeholder.title")
		placeholderView.image = UIImage(named: "placeholder_welcome")
		placeholderView.addLabel(String(key: "onboarding.placeholder.label"))
		
		let signInButton:LY_Button = .init(String(key: "onboarding.placeholder.signIn.button")) { [weak self] _ in
			
			self?.navigationController?.pushViewController(LY_Onboarding_SignIn_ViewController(), animated: true)
		}
		signInButton.titleFont = Fonts.Button.Title.withSize(Fonts.Size)
		signInButton.style = .tinted
		
		let signUpButton:LY_Button = .init(String(key: "onboarding.placeholder.signUp.button")) { [weak self] _ in
			
			self?.navigationController?.pushViewController(LY_Onboarding_SignUp_ViewController(), animated: true)
		}
		signUpButton.titleFont = Fonts.Button.Title.withSize(Fonts.Size)
		
		let stackView:UIStackView = .init(arrangedSubviews: [signInButton,signUpButton])
		stackView.axis = .horizontal
		stackView.spacing = UI.Margins
		stackView.alignment = .fill
		placeholderView.contentStackView.addArrangedSubview(stackView)
		
		placeholderView.contentStackView.addArrangedSubview(LY_Account_Social_StackView())
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		navigationController?.setNavigationBarHidden(true, animated: true)
	}
	
	public override func viewWillDisappear(_ animated: Bool) {
		
		super.viewWillDisappear(animated)
		
		navigationController?.setNavigationBarHidden(false, animated: true)
	}
}
