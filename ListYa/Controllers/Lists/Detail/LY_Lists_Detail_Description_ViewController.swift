//
//  LY_Lists_Detail_Description_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 11/05/2023.
//

import Foundation
import UIKit
import FirebaseStorage

public class LY_Lists_Detail_Description_ViewController : LY_ViewController {
	
	public var list:LY_List? {
		
		didSet {
			
			navigationItem.title = list?.fullName
			
			imageView.url = list?.pictureUrl
			imageView.isHidden = imageView.url?.isEmpty ?? true
			
//			if list?.pictureUrl?.isEmpty ?? true && list?.description?.isEmpty ?? true {
//				
//				let placeholderView:LY_Placeholder_View = view.showPlaceholder(.Empty)
//				placeholderView.addLabel(String(key: "list.description.placeholder"))
//				placeholderView.addButton(String(key: "list.description.placeholder.button")) { [weak self] _ in
//					
//					self?.view.dismissPlaceholder()
//					
//					if self?.list?.isOwner ?? false || LY_User.current?.isAdmin ?? false {
//						
//						self?.setEditing(true, animated: false)
//					}
//				}
//			}
//			else {
//				
//				updateBarButtonItems()
//			}
			
			let personsNumber = list?.persons ?? 0
			let personsString = personsNumber == 0 ? String(key: "list.persons.unknown") : "\(personsNumber)"
			
			personsLabel.text = [personsString,"\n",String(key: "list.persons.label")].compactMap({ $0 }).joined(separator: " ")
			personsLabel.set(font:Fonts.Content.Title.H3, color: personsNumber == 0 ? Colors.Content.Text.withAlphaComponent(0.5) : Colors.Primary, string: personsString)
			
			setDescription()
		}
	}
	private lazy var fontSizeStepperValue:Int = 0
	public lazy var fontSizeStepper:LY_Stepper = {
		
		$0.setDecrementImage(UIImage(systemName: "textformat.size.smaller"), for: .normal)
		$0.setDecrementImage(UIImage(systemName: "textformat.size.smaller")?.withTintColor(Colors.Content.Text.withAlphaComponent(0.5), renderingMode: .alwaysOriginal), for: .disabled)
		$0.setIncrementImage(UIImage(systemName: "textformat.size.larger"), for: .normal)
		$0.setIncrementImage(UIImage(systemName: "textformat.size.larger")?.withTintColor(Colors.Content.Text.withAlphaComponent(0.5), renderingMode: .alwaysOriginal), for: .disabled)
		$0.addAction(.init(handler: { [weak self] _ in
			
			let stepperValue = Int(self?.fontSizeStepper.value ?? 0.0)
			
			let fontClosure:((NSAttributedString?)->NSAttributedString?) = { attributedText in
				
				if let attributedText = attributedText {
					
					let mutableAttributedString = NSMutableAttributedString(attributedString: attributedText)
					
					mutableAttributedString.enumerateAttributes(in: NSRange(location: 0, length: mutableAttributedString.length), options: []) { attributes, range, _ in
						
						var updatedAttributes = attributes
						
						if let existingFont = attributes[NSAttributedString.Key.font] as? UIFont {
							
							let updatedFont = existingFont.withSize(existingFont.pointSize + (stepperValue > self?.fontSizeStepperValue ?? 0 ? 1 : -1))
							updatedAttributes[NSAttributedString.Key.font] = updatedFont
						}
						
						mutableAttributedString.setAttributes(updatedAttributes, range: range)
					}
					
					return mutableAttributedString
				}
				
				return nil
			}
			
			self?.label.attributedText = fontClosure(self?.label.attributedText)
			self?.textView.attributedText = fontClosure(self?.textView.attributedText)
			
			self?.fontSizeStepperValue = stepperValue
			
		}), for: .valueChanged)
		return $0
		
	}(LY_Stepper())
	private lazy var scrollView:UIScrollView = {
		
		$0.clipsToBounds = false
		
		let stackView:UIStackView = .init(arrangedSubviews: [imageView,detailsStackView,label,textView])
		stackView.axis = .vertical
		stackView.spacing = UI.Margins
		$0.addSubview(stackView)
		stackView.snp.makeConstraints { make in
			make.edges.width.equalToSuperview().inset(UI.Margins)
		}
		
		return $0
		
	}(UIScrollView())
	public lazy var imageView:LY_ImageView = {
		
		$0.contentMode = .scaleAspectFill
		$0.layer.masksToBounds = true
		$0.layer.cornerRadius = UI.CornerRadius
		$0.backgroundColor = Colors.Content.Text.withAlphaComponent(0.1)
		$0.snp.makeConstraints { make in
			make.height.equalTo(200)
		}
		return $0
		
	}(LY_ImageView())
	public lazy var addPictureButton:LY_Button = {
		
		let libraryState = UIImagePickerController.isSourceTypeAvailable(.photoLibrary)
		let cameraState = UIImagePickerController.isSourceTypeAvailable(.camera)
		$0.isHidden = !libraryState && !cameraState
		$0.image = UIImage(systemName: "photo")
		$0.style = .tinted
		$0.titleFont = Fonts.Content.Text.Bold
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins/3, vertical: 1)
		return $0
		
	}(LY_Button(String(key: "list.description.picture.button")) { [weak self] _ in
		
		self?.promptImageAlert()
	})
	private lazy var personsLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-3)
		$0.textAlignment = .center
		return $0
		
	}(LY_Label())
	private lazy var consumablesButton:LY_Button = {
		
		$0.image = UIImage(systemName: "list.bullet")?.applyingSymbolConfiguration(.init(scale: .medium))
		$0.style = .tinted
		$0.isPrimary = false
		$0.titleFont = Fonts.Content.Text.Bold
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins/3, vertical: 1)
		return $0
		
	}(LY_Button(String(key: "list.description.elements.button")) { [weak self] _ in
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = self?.list?.fullName
		alertController.add(self?.list?.consumables.compactMap({ $0.fullName }).joined(separator: "\n"))
		alertController.addDismissButton()
		alertController.present(as: .Sheet)
	})
	private lazy var detailsStackView:UIStackView = {
		
		$0.axis = .horizontal
		$0.alignment = .center
		$0.spacing = UI.Margins
		return $0
		
	}(UIStackView(arrangedSubviews: [personsLabel,consumablesButton,addPictureButton]))
	public lazy var label:LY_Label = .init()
	private lazy var titleButton:LY_Button = createStyleButton("textformat")
	private lazy var boldButton:LY_Button = createStyleButton("bold")
	private lazy var italicButton:LY_Button = createStyleButton("italic")
	private lazy var underlineButton:LY_Button = createStyleButton("underline")
	private lazy var confirmButton:LY_Button = {
		
		$0.titleFont = Fonts.Button.Title.withSize(Fonts.Size-2)
		$0.style = .solid
		$0.isPrimary = true
		$0.snp.makeConstraints { make in
			make.width.equalTo(2.5*UI.Margins)
		}
		return $0
		
	}(LY_Button(String(key: "list.description.confirm.button")) { [weak self] _ in
		
		self?.textView.resignFirstResponder()
	})
	private lazy var listButton:LY_Button = createStyleButton("list.bullet")
	public lazy var textView:LY_TextView = {
		
		$0.text = String(key: "list.description.placeholder")
		$0.didChangeEditing = { [weak self] textView in
			
			if let scrollView = self?.scrollView, scrollView.contentSize.height > scrollView.frame.size.height - 2*UI.Margins {
				
				let bottomOffset = CGPoint(x: 0, y: scrollView.contentSize.height - scrollView.bounds.height + scrollView.contentInset.bottom)
				scrollView.setContentOffset(bottomOffset, animated: true)
			}
		}
		$0.didBeginEditing = { [weak self] textView in
			
			self?.fontSizeStepperValue = 0
			self?.fontSizeStepper.isEnabled = false
			self?.fontSizeStepper.value = Double(self?.fontSizeStepperValue ?? 0)
			
			self?.setDescription()
			
			if textView?.text == String(key: "list.description.placeholder") {
				
				textView?.text = nil
			}
		}
		$0.didEndEditing = { [weak self] textView in
			
			self?.fontSizeStepper.isEnabled = true
			
			if textView?.text.isEmpty ?? false {
				
				textView?.text = String(key: "list.description.placeholder")
			}
		}
		$0.didReturn = { [weak self] textView in
			
			if let index = textView?.typingAttributes.firstIndex(where: { $0.key == .font && ($0.value as? UIFont) == Fonts.Content.Title.H3 }),
			   index.hashValue < textView?.typingAttributes.count ?? 0 {
				
				textView?.typingAttributes.remove(at: index)
			}
			
			if let selectedTextRange = self?.textView.selectedTextRange, let currentLineRange = self?.textView.tokenizer.rangeEnclosingPosition(selectedTextRange.start, with: .line, inDirection: UITextDirection(rawValue: UITextStorageDirection.backward.rawValue)), let currentLineText = self?.textView.text(in: currentLineRange), currentLineText.contains("• "), let attributedText = self?.textView.attributedText, let selectedRange = self?.textView.selectedRange {
				
				UIApplication.wait(0.01) { [weak self] in
					
					let attributedString:NSMutableAttributedString = .init(attributedString: attributedText)
					attributedString.insert(.init(string: "\n• "), at: selectedRange.location)
					self?.textView.attributedText = attributedString
					self?.textView.selectedRange = NSRange(location: selectedRange.location + 3, length: 0)
				}
			}
		}
		$0.didSelect = { [weak self] textView in
			
			self?.titleButton.style = .bordered
			self?.boldButton.style = .bordered
			self?.italicButton.style = .bordered
			self?.underlineButton.style = .bordered
			self?.listButton.style = .bordered
			
			if let selectedRange = textView?.selectedRange {
				
				if selectedRange.length > 0 {
					
					var titleFonts:[UIFont] = .init()
					var boldFonts:[UIFont] = .init()
					var italicFonts:[UIFont] = .init()
					var underlines:[Int] = .init()
					
					textView?.attributedText.enumerateAttributes(in: selectedRange, using: { [weak self] attributes, range, stop in
						
						titleFonts.append(contentsOf: attributes.filter({ $0.key == .font }).compactMap({ $0.value as? UIFont }).filter({ !titleFonts.contains($0) }))
						self?.titleButton.style = !titleFonts.isEmpty && titleFonts.allSatisfy({ [Fonts.Content.Title.H3].contains($0) }) ? .solid : .bordered
						
						boldFonts.append(contentsOf: attributes.filter({ $0.key == .font }).compactMap({ $0.value as? UIFont }).filter({ !boldFonts.contains($0) }))
						self?.boldButton.style = !boldFonts.isEmpty && boldFonts.allSatisfy({ [Fonts.Content.Text.Bold,Fonts.Content.Text.BoldItalic].contains($0) }) ? .solid : .bordered
						
						italicFonts.append(contentsOf: attributes.filter({ $0.key == .font }).compactMap({ $0.value as? UIFont }).filter({ !italicFonts.contains($0) }))
						self?.italicButton.style = !italicFonts.isEmpty && italicFonts.allSatisfy({ [Fonts.Content.Text.Italic,Fonts.Content.Text.BoldItalic].contains($0) }) ? .solid : .bordered
						
						if !attributes.keys.contains(.underlineStyle) && !underlines.contains(0) {
							
							underlines.append(0)
						}
						
						underlines.append(contentsOf: attributes.filter({ $0.key == .underlineStyle }).compactMap({ $0.value as? Int }).filter({ !underlines.contains($0) }))
						self?.underlineButton.style = !underlines.isEmpty && underlines.allSatisfy({ $0 == NSUnderlineStyle.single.rawValue }) ? .solid : .bordered
					})
				}
				else {
					
					self?.titleButton.style = textView?.typingAttributes.filter({ $0.key == .font }).compactMap({ $0.value as? UIFont }).contains(Fonts.Content.Title.H3) ?? false ? .solid : .bordered
					self?.boldButton.style = textView?.typingAttributes.filter({ $0.key == .font }).compactMap({ $0.value as? UIFont }).contains(where: { [Fonts.Content.Text.Bold,Fonts.Content.Text.BoldItalic].contains($0) }) ?? false ? .solid : .bordered
					self?.italicButton.style = textView?.typingAttributes.filter({ $0.key == .font }).compactMap({ $0.value as? UIFont }).contains(where: { [Fonts.Content.Text.Italic,Fonts.Content.Text.BoldItalic].contains($0) }) ?? false ? .solid : .bordered
					self?.underlineButton.style = textView?.typingAttributes.filter({ $0.key == .underlineStyle }).compactMap({ $0.value as? Int }).contains(NSUnderlineStyle.single.rawValue) ?? false ? .solid : .bordered
				}
				
				if let selectedTextRange = self?.textView.selectedTextRange, let currentLineRange = self?.textView.tokenizer.rangeEnclosingPosition(selectedTextRange.start, with: .line, inDirection: UITextDirection(rawValue: UITextStorageDirection.backward.rawValue)), let currentLineText = self?.textView.text(in: currentLineRange) {
					
					self?.listButton.style = currentLineText.contains("• ") ? .solid : .bordered
				}
			}
		}
		
		let stackView:UIStackView = .init(frame: CGRect(x: 0, y: 0, width: 10, height: 4.5*UI.Margins))
		stackView.backgroundColor = Colors.Background.View
		stackView.axis = .horizontal
		stackView.alignment = .fill
		stackView.isLayoutMarginsRelativeArrangement = true
		stackView.layoutMargins = .init(UI.Margins)
		stackView.addLine(position: .top)
		stackView.spacing = UI.Margins/2
		stackView.addArrangedSubview(titleButton)
		stackView.addArrangedSubview(boldButton)
		stackView.addArrangedSubview(italicButton)
		stackView.addArrangedSubview(underlineButton)
		stackView.addArrangedSubview(.init())
		stackView.addArrangedSubview(listButton)
		stackView.addArrangedSubview(confirmButton)
		$0.inputAccessoryView = stackView
		
		return $0
		
	}(LY_TextView())
	
	public override func loadView() {
		
		super.loadView()
		
		isModal = true
		
		view.addSubview(scrollView)
		scrollView.snp.makeConstraints { make in
			make.edges.equalTo(view.safeAreaLayoutGuide)
		}
	}
	
//	public override func setEditing(_ editing: Bool, animated: Bool) {
//		
//		super.setEditing(editing, animated: animated)
//		
//		updateBarButtonItems()
//		
//		if !editing {
//			
//			textView.resignFirstResponder()
//		}
//	}
	
//	private func updateBarButtonItems() {
//		
//		var rightBarButtonItems:[UIBarButtonItem] = [
//		
//			.init(customView: fontSizeStepper)
//		]
//		
//		if !(list?.isOwner ?? false || LY_User.current?.isAdmin ?? false) {
//			
//			addPictureButton.isHidden = true
//			label.isHidden = false
//			textView.isHidden = true
//		}
//		else {
//			
//			rightBarButtonItems.append(.init(systemItem: .save, primaryAction: .init(handler: { [weak self] _ in
//				
//				self?.textView.resignFirstResponder()
//				self?.isEditing = false
//				self?.navigationItem.rightBarButtonItems?.forEach({ $0.isEnabled = false })
//				self?.addPictureButton.isLoading = true
//				
//				self?.update({ error in
//					
//					self?.navigationItem.rightBarButtonItems?.forEach({ $0.isEnabled = true })
//					self?.addPictureButton.isLoading = false
//					
//					if let error = error {
//						
//						LY_Alert_Controller.present(error)
//					}
//				})
//			})))
//			
//			addPictureButton.isHidden = false
//			label.isHidden = true
//			textView.isHidden = false
//		}
//		
//		if !(list?.isOwner ?? false) && LY_User.current?.isAdmin ?? false {
//			
//			rightBarButtonItems.append(editButtonItem)
//		}
//		
//		navigationItem.rightBarButtonItems = rightBarButtonItems
//	}
	
	private func promptImageAlert() {
		
		let libraryState = UIImagePickerController.isSourceTypeAvailable(.photoLibrary)
		let cameraState = UIImagePickerController.isSourceTypeAvailable(.camera)
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = String(key: "list.description.picture.alert.title")
		alertController.add(String(key: "list.description.picture.alert.content"))
		
		if libraryState {
			
			alertController.addButton(title: String(key: "list.description.picture.alert.library")) { [weak self] _ in
				
				alertController.close { [weak self] in
					
					self?.promptImagePicker(sourceType: .photoLibrary)
				}
			}
		}
		
		if cameraState {
			
			alertController.addButton(title: String(key: "list.description.picture.alert.camera")) { [weak self] _ in
				
				alertController.close { [weak self] in
					
					self?.promptImagePicker(sourceType: .camera)
				}
			}
		}
		
		alertController.addCancelButton()
		alertController.present(as: .Sheet)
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
	
	private func createStyleButton(_ systemName:String) -> LY_Button {
		
		let button:LY_Button = .init() { [weak self] button in
			
			if let attributedText = self?.textView.attributedText, let selectedRange = self?.textView.selectedRange {
				
				if button?.style == .bordered {
					
					if button == self?.boldButton || button == self?.italicButton || button == self?.listButton {
						
						self?.titleButton.style = .bordered
					}
					else if button == self?.titleButton {
						
						self?.boldButton.style = .bordered
						self?.italicButton.style = .bordered
						self?.listButton.style = .bordered
					}
				}
				
				button?.style = button?.style == .bordered ? .solid : .bordered
				
				let listState = self?.listButton.style == .solid
				let titleState = self?.titleButton.style == .solid
				let boldState = self?.boldButton.style == .solid
				let italicState = self?.italicButton.style == .solid
				let underlineState = self?.underlineButton.style == .solid
				
				let attributes:[NSAttributedString.Key: Any] = [.font: titleState ? Fonts.Content.Title.H3 : italicState ? boldState ? Fonts.Content.Text.BoldItalic : Fonts.Content.Text.Italic : boldState ? Fonts.Content.Text.Bold : Fonts.Content.Text.Regular, .underlineStyle: underlineState ? NSUnderlineStyle.single.rawValue : 0]
				
				if selectedRange.length > 0 {
					
					let attributedString:NSMutableAttributedString = .init(attributedString: attributedText)
					attributedString.addAttributes(attributes, range: selectedRange)
					
					if titleState {
						
						attributedString.insert(.init(string: "\n\n"), at: selectedRange.location + selectedRange.length)
						attributedString.insert(.init(string: "\n\n"), at: selectedRange.location)
					}
					else if listState {
						
						attributedString.insert(.init(string: "\n"), at: selectedRange.location + selectedRange.length)
						attributedString.insert(.init(string: "\n• "), at: selectedRange.location)
					}
					
					self?.textView.attributedText = attributedString
					
					if titleState {
						
						self?.textView.selectedRange = NSRange(location: selectedRange.location + 2 + selectedRange.length, length: 0)
					}
					else if listState {
						
						self?.textView.selectedRange = NSRange(location: selectedRange.location + 3 + selectedRange.length, length: 0)
					}
				}
				else {
					
					if titleState {
						
						if selectedRange.location != 0 {
							
							let attributedString:NSMutableAttributedString = .init(attributedString: attributedText)
							attributedString.insert(.init(string: "\n\n\n\n"), at: selectedRange.location)
							self?.textView.attributedText = attributedString
							self?.textView.selectedRange = NSRange(location: selectedRange.location + 2, length: 0)
						}
					}
					else if listState {
						
						let attributedString:NSMutableAttributedString = .init(attributedString: attributedText)
						attributedString.insert(.init(string: (selectedRange.location != 0 ? "\n" : "") + "• "), at: selectedRange.location)
						self?.textView.attributedText = attributedString
						self?.textView.selectedRange = NSRange(location: selectedRange.location + 3, length: 0)
					}
					
					self?.textView.typingAttributes = attributes
					
					self?.textView.didSelect?(self?.textView)
				}
			}
		}
		button.style = .bordered
		button.isPrimary = false
		button.image = UIImage(systemName: systemName)?.applyingSymbolConfiguration(.init(scale: .small))
		button.snp.makeConstraints { make in
			make.width.equalTo(2.5*UI.Margins)
		}
		return button
	}
	
	public func update(_ completion:((Error?)->Void)?) {
		
		if let attributedText = textView.attributedText, 
			let rtfData = try?attributedText.data(from: .init(location: 0, length: attributedText.length), documentAttributes: [.documentType: NSAttributedString.DocumentType.rtf]),
			let rtfString = String(data: rtfData, encoding: .utf8) {
			
			list?.description = rtfString
		}
		
		completion?(nil)
	}
	
	public func setDescription() {
		
		if let description = list?.description, !description.isEmpty {
			
			label.attributedText = description.rtfAttributedString
			textView.attributedText = description.rtfAttributedString
		}
		else {
			
			label.text = String(key: "list.description.placeholder")
			textView.text = String(key: "list.description.placeholder")
		}
	}
}

extension LY_Lists_Detail_Description_ViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
	
	public func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
		
		picker.presentingViewController?.dismiss(animated: true, completion: nil)
	}
	
	public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
		
		picker.presentingViewController?.dismiss(animated: true, completion: nil)
		
		let image = (info[.originalImage] as? UIImage)?.scalePreservingAspectRatio(targetSize: .init(width: 150, height: 150))
		
		if let data = image?.png(), let id = list?.id {
			
			let listImgReference = Storage.storage().reference().child("list_pictures").child("\(id).png")
			
			addPictureButton.isLoading = true
			
			listImgReference.putData(data, metadata: nil) { [weak self] _, error in
				
				self?.addPictureButton.isLoading = false
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					self?.addPictureButton.isLoading = true
					
					listImgReference.downloadURL() { [weak self] url, error in
						
						self?.addPictureButton.isLoading = false
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
						}
						else if let url = url {
							
							self?.list?.pictureUrl = url.absoluteString
							
							self?.navigationItem.rightBarButtonItems?.forEach({ $0.isEnabled = false })
							self?.addPictureButton.isLoading = true
							
							self?.update({ error in
								
								self?.navigationItem.rightBarButtonItems?.forEach({ $0.isEnabled = true })
								self?.addPictureButton.isLoading = false
								
								if let error = error {
									
									LY_Alert_Controller.present(error)
								}
								else {
									
									self?.list = self?.list
								}
							})
						}
					}
				}
			}
		}
	}
}
