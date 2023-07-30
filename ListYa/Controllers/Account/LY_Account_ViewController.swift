//
//  LY_Account_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 10/05/2023.
//

import Foundation
import UIKit
import Alamofire
import AlamofireImage

public class LY_Account_ViewController : LY_ViewController {
	
	private lazy var credentialsStackView:UIStackView = {
		
		$0.axis = .vertical
		$0.spacing = UI.Margins
		
		$0.addArrangedSubview(emailTextField)
		var emailDidChange:Bool = false
		
		$0.addArrangedSubview(passwordTextField)
		var passwordDidChange:Bool = false
		
		$0.addArrangedSubview(passwordValidationStackView)
		
		return $0
		
	}(UIStackView())
	private lazy var profilePictureView:UIView = {
		
		$0.addSubview(profilePictureImageView)
		profilePictureImageView.snp.makeConstraints { make in
			make.center.height.equalToSuperview()
		}
		return $0
		
	}(UIView())
	private lazy var profilePictureImageView:UIImageView = {
		
		$0.contentMode = .scaleAspectFill
		$0.clipsToBounds = true
		$0.isUserInteractionEnabled = UIImagePickerController.isSourceTypeAvailable(.photoLibrary) || UIImagePickerController.isSourceTypeAvailable(.camera)
		$0.snp.makeConstraints { make in
			make.size.equalTo(12*UI.Margins)
		}
		$0.layer.cornerRadius = (12*UI.Margins)/2.5
		$0.layer.masksToBounds = true
		
		let libraryState = UIImagePickerController.isSourceTypeAvailable(.photoLibrary)
		let cameraState = UIImagePickerController.isSourceTypeAvailable(.camera)
		
		if libraryState || cameraState {
			
			let label:LY_Label = .init(String(key: "account.picture.button"))
			label.backgroundColor = UIColor.black.withAlphaComponent(0.5)
			label.textAlignment = .center
			label.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
			label.textColor = .white
			$0.addSubview(label)
			label.snp.makeConstraints { make in
				make.width.bottom.centerX.equalToSuperview()
				make.height.equalToSuperview().multipliedBy(0.2)
			}
			$0.addGestureRecognizer(UITapGestureRecognizer(block: { gestureRecognizer in
				
				let alertController:LY_Alert_Controller = .init()
				alertController.title = String(key: "account.picture.alert.title")
				alertController.add(String(key: "account.picture.alert.label"))

				if libraryState {

					alertController.addButton(title: String(key: "account.picture.alert.library")) { [weak self] _ in

						alertController.close { [weak self] in

							self?.promptImagePicker(sourceType: .photoLibrary)
						}
					}
				}

				if cameraState {

					alertController.addButton(title: String(key: "account.picture.alert.camera")) { [weak self] _ in

						alertController.close { [weak self] in

							self?.promptImagePicker(sourceType: .camera)
						}
					}
				}

				alertController.addCancelButton()
				alertController.present(as: .Sheet)
			}))
		}
		return $0
		
	}(UIImageView(image: UIImage(named: "placeholder_profile")))
	private var displayNameDidChange:Bool = false
	private lazy var displayNameTextField:LY_TextField = {
		
		$0.isMandatory = true
		$0.placeholder = String(key: "account.displayName.placeholder")
		$0.changeHandler = { [weak self] _ in
			
			self?.displayNameDidChange = true
			self?.updateButton()
		}
		return $0
		
	}(LY_TextField())
	private var emailDidChange:Bool = false
	private lazy var emailTextField:LY_TextField = {
		
		$0.isMandatory = true
		$0.type = .email
		$0.placeholder = String(key: "account.email.placeholder")
		$0.changeHandler = { [weak self] _ in
			
			self?.emailDidChange = true
			self?.updateButton()
		}
		return $0
		
	}(LY_TextField())
	private var passwordDidChange:Bool = false
	private lazy var passwordTextField:LY_TextField = {
		
		$0.isMandatory = true
		$0.type = .password
		$0.placeholder = String(key: "account.password.placeholder")
		$0.changeHandler = { [weak self] _ in
			
			self?.passwordDidChange = true
			self?.passwordValidationStackView.password = self?.passwordTextField.text
			self?.updateButton()
		}
		return $0
		
	}(LY_TextField())
	private lazy var passwordValidationStackView:LY_Account_PasswordValidation_StackView = .init()
	private lazy var button:LY_Button = .init(String(key: "account.placeholder.button")) { [weak self] button in
		
		UIApplication.hideKeyboard()
		
		let updateClosure:((LY_Button?)->Void) = { button in
			
			button?.isLoading = true
			
			var errors:[Error?] = .init()
			let taskGroup = DispatchGroup()
			
			if self?.displayNameDidChange ?? false {
				
				taskGroup.enter()
				
				LY_User.update(displayName: self?.displayNameTextField.text) { error in
					
					errors.append(error)
					taskGroup.leave()
				}
			}
			
			if self?.emailDidChange ?? false {
				
				taskGroup.enter()
				
				LY_Account.shared.update(email: self?.emailTextField.text) { error in
					
					errors.append(error)
					taskGroup.leave()
				}
			}
			
			if self?.passwordDidChange ?? false {
				
				taskGroup.enter()
				
				LY_Account.shared.update(password: self?.passwordTextField.text) { error in
					
					errors.append(error)
					taskGroup.leave()
				}
			}
			
			taskGroup.notify(queue: .main) {
				
				button?.isLoading = false
				
				if !errors.allSatisfy({ $0 == nil }) {
					
					LY_Alert_Controller.present(LY_Error(String(key: "account.reautenticate.update.alert.error")))
				}
				else {
					
					LY_AlertView.present(title: String(key: "account.reautenticate.update.alert.success"), preset: .done)
				}
			}
		}
		
		if self?.emailDidChange ?? false || self?.passwordDidChange ?? true {
			
			let alertController:LY_Alert_Controller = .init()
			alertController.title = String(key: "account.reautenticate.update.alert.title")
			alertController.add(String(key: "account.reautenticate.update.alert.label"))
			
			let reauthenticatePasswordTextField:LY_TextField = .init()
			reauthenticatePasswordTextField.isMandatory = true
			reauthenticatePasswordTextField.type = .password
			reauthenticatePasswordTextField.placeholder = String(key: "account.reautenticate.update.alert.password.placeholder")
			alertController.add(reauthenticatePasswordTextField)
			
			let reauthenticatePasswordValidationStackView:LY_Account_PasswordValidation_StackView = .init()
			alertController.add(reauthenticatePasswordValidationStackView)
			
			let button = alertController.addButton(title: String(key: "account.reautenticate.update.alert.button")) { [weak self] reauthenticateButton in
				
				reauthenticateButton?.isLoading = true
				
				LY_Account.shared.reauthenticate(with: reauthenticatePasswordTextField.text) { [weak self] error in
					
					reauthenticateButton?.isLoading = false
					
					alertController.close() { [weak self] in
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
						}
						else {
							
							updateClosure(button)
						}
					}
				}
			}
			button.isEnabled = false
			
			reauthenticatePasswordTextField.changeHandler = { _ in
				
				reauthenticatePasswordValidationStackView.password = reauthenticatePasswordTextField.text
				button.isEnabled = reauthenticatePasswordTextField.text?.isValidPassword ?? false
			}
			
			alertController.addCancelButton()
			alertController.present()
		}
		else {
			
			updateClosure(button)
		}
	}
	private lazy var tipInAppPurchaseView:LY_InAppPurchase_Tip_View = .init()
	
	public override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
		
		super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
		
		tabBarItem = .init(title: String(key: "tabBar.account"), image: UIImage(systemName: "person"), tag: LY_TabBarController.Indexes.Account.rawValue)
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func loadView() {
		
		super.loadView()
		
		navigationItem.title = String(key: "account.title")
		
		let inAppRemoveAds = UserDefaults.get(.inAppRemoveAds) as? Bool ?? false
		
		let inAppPurchaseButton:LY_Button = .init(String(key: "account.inapp.removeAds")) { button in
			
			button?.isLoading = true
			
			LY_InAppPurchase.shared.removeAds {
				
				button?.isLoading = false
			}
		}
		inAppPurchaseButton.titleFont = Fonts.Navigation.Button
		inAppPurchaseButton.style = .transparent
		inAppPurchaseButton.snp.removeConstraints()
		inAppPurchaseButton.showTouchEffect = false
		inAppPurchaseButton.configuration?.contentInsets = .zero
		
		navigationItem.leftBarButtonItem = .init(customView: inAppPurchaseButton)
		navigationItem.leftBarButtonItem?.customView?.isHidden = inAppRemoveAds
		
		navigationItem.rightBarButtonItem = .init(title: String(key: "account.signOut.button"), primaryAction: .init(handler: { _ in
			
			let alertController = LY_Alert_Controller.presentLoading()
			
			LY_Account.shared.signOut { error in
				
				alertController.close() {
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						LY_AlertView.present(title: String(key: "account.signOut.alert.success"), preset: .done)
					}
				}
			}
		}))
		
		placeholderView.contentStackView.insertArrangedSubview(tipInAppPurchaseView, at: 0)
		tipInAppPurchaseView.isHidden = inAppRemoveAds
		
		placeholderView.contentStackView.insertArrangedSubview(LY_Share_Tip_View(), at: 1)
		
		placeholderView.title = String(key: "account.placeholder.title")
		placeholderView.contentStackView.addArrangedSubview(profilePictureView)
		placeholderView.addLabel(String(key: "account.placeholder.label"))
		placeholderView.contentStackView.addArrangedSubview(displayNameTextField)
		placeholderView.contentStackView.addArrangedSubview(credentialsStackView)
		placeholderView.contentStackView.addArrangedSubview(button)
		
		let deleteButton = placeholderView.addButton(String(key: "account.delete.button")) { button in
			
			let alertController:LY_Alert_Controller = .init()
			alertController.title = String(key: "account.delete.alert.title")
			alertController.add(String(key: "account.delete.alert.label"))
			let deleteAlertButton = alertController.addButton(title: String(key: "account.delete.alert.button")) { deleteAlertButton in
				
				alertController.close() {
					
					let deleteClosure:((LY_Button?)->Void) = { button in
						
						button?.isLoading = true
						
						LY_Account.shared.delete { error in
							
							button?.isLoading = false
							
							if let error = error {
								
								LY_Alert_Controller.present(error)
							}
							else {
								
								LY_AlertView.present(title: String(key: "account.reautenticate.delete.alert.success"), preset: .done)
							}
						}
					}
					
					if LY_Account.shared.signInType == .Email {
						
						let alertController:LY_Alert_Controller = .init()
						alertController.title = String(key: "account.reautenticate.delete.alert.title")
						alertController.add(String(key: "account.reautenticate.delete.alert.label"))
						
						let reauthenticatePasswordTextField:LY_TextField = .init()
						reauthenticatePasswordTextField.isMandatory = true
						reauthenticatePasswordTextField.type = .password
						reauthenticatePasswordTextField.placeholder = String(key: "account.reautenticate.delete.alert.password.placeholder")
						alertController.add(reauthenticatePasswordTextField)
						
						let reauthenticatePasswordValidationStackView:LY_Account_PasswordValidation_StackView = .init()
						alertController.add(reauthenticatePasswordValidationStackView)
						
						let button = alertController.addButton(title: String(key: "account.reautenticate.delete.alert.button")) { reauthenticateButton in
							
							reauthenticateButton?.isLoading = true
							
							LY_Account.shared.reauthenticate(with: reauthenticatePasswordTextField.text) { error in
								
								reauthenticateButton?.isLoading = false
								
								alertController.close() {
									
									if let error = error {
										
										LY_Alert_Controller.present(error)
									}
									else {
										
										deleteClosure(button)
									}
								}
							}
						}
						button.isEnabled = false
						
						reauthenticatePasswordTextField.changeHandler = { _ in
							
							reauthenticatePasswordValidationStackView.password = reauthenticatePasswordTextField.text
							button.isEnabled = reauthenticatePasswordTextField.text?.isValidPassword ?? false
						}
						
						alertController.addCancelButton()
						alertController.present()
					}
					else if LY_Account.shared.signInType == .Apple {
						
						LY_Account.shared.reauthenticateWithApple { error in
							
							if let error = error {
								
								LY_Alert_Controller.present(error)
							}
							else {
								
								deleteClosure(deleteAlertButton)
							}
						}
					}
					else if LY_Account.shared.signInType == .Google {
						
						LY_Account.shared.reauthenticateWithGoogle { error in
							
							if let error = error {
								
								LY_Alert_Controller.present(error)
							}
							else {
								
								deleteClosure(deleteAlertButton)
							}
						}
					}
				}
			}
			deleteAlertButton.isDelete = true
			alertController.addCancelButton()
			alertController.present()
		}
		deleteButton.style = .transparent
		deleteButton.isDelete = true
		deleteButton.titleFont = Fonts.Button.Title.withSize(Fonts.Size-2)
		deleteButton.configuration?.contentInsets = .zero
		
		NotificationCenter.add(.updateAccount) { [weak self] _ in
			
			self?.initValues()
		}
		
		NotificationCenter.add(.updateInAppPurchaseRemoveAds) { [weak self] _ in
			
			let inAppRemoveAds = UserDefaults.get(.inAppRemoveAds) as? Bool ?? false
			
			self?.navigationItem.leftBarButtonItem?.customView?.isHidden = inAppRemoveAds
			self?.tipInAppPurchaseView.isHidden = inAppRemoveAds
		}
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		initValues()
	}
	
	private func initValues() {
		
		profilePictureImageView.image = UIImage(named: "placeholder_profile")
		
		profilePictureImageView.showLoadingIndicatorView()
		
		LY_User.get(LY_Account.shared.user?.uid) { [weak self] user, _ in
			
			self?.profilePictureImageView.dismissLoadingIndicatorView()
			
			if let pictureUrl = user?.pictureUrl {
				
				self?.profilePictureImageView.showLoadingIndicatorView()
				
				AF.request(pictureUrl).responseImage { [weak self] response in
					
					self?.profilePictureImageView.dismissLoadingIndicatorView()
					
					if let image = response.value {
						
						self?.profilePictureImageView.image = image
					}
				}
			}
		}
		
		credentialsStackView.isHidden = LY_Account.shared.signInType != .Email
		
		displayNameDidChange = false
		
		LY_User.get(LY_Account.shared.user?.uid) { [weak self] user, _ in
			
			self?.displayNameTextField.text = user?.displayName
		}
		
		emailDidChange = false
		emailTextField.text = LY_Account.shared.user?.email
		
		passwordDidChange = false
		passwordTextField.text = LY_Account.shared.isLoggedIn ? String.randomPassword : nil
		passwordValidationStackView.isHidden = true
		passwordValidationStackView.password = nil
		
		button.isEnabled = false
	}
	
	private func updateButton() {
		
		button.isEnabled =
		(displayNameDidChange && (displayNameTextField.text?.isValidDisplayName ?? false)) ||
		(emailDidChange && (emailTextField.text?.isValidEmail ?? false)) ||
		(passwordDidChange && (passwordTextField.text?.isValidPassword ?? false))
	}
	
	private func promptImagePicker(sourceType: UIImagePickerController.SourceType) {
		
		if UIImagePickerController.isSourceTypeAvailable(sourceType) {
			
			LY_Authorizations.shared.askIfNeeded(sourceType == .camera ? .camera : .photoLibrary) { [weak self] state in
				
				let imagePickerController: UIImagePickerController = .init()
				imagePickerController.sourceType = sourceType
				imagePickerController.delegate = self
				UI.MainController.present(imagePickerController, animated: true, completion: nil)
			}
		}
	}
}

extension LY_Account_ViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
	
	public func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
		
		picker.presentingViewController?.dismiss(animated: true, completion: nil)
	}
	
	public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
		
		picker.presentingViewController?.dismiss(animated: true, completion: nil)
		
		profilePictureImageView.showLoadingIndicatorView()
		
		let image = (info[.originalImage] as? UIImage)?.scalePreservingAspectRatio(targetSize: .init(width: 150, height: 150))
		
		LY_User.update(profilePicture: image) { [weak self] error in
			
			self?.profilePictureImageView.dismissLoadingIndicatorView()
			
			if let error = error {
				
				LY_Alert_Controller.present(error)
			}
			else{
				
				self?.profilePictureImageView.image = image
			}
		}
	}
}
