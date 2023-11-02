//
//  LY_Lists_Custom_Detail_Description_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 05/05/2023.
//

import Foundation
import UIKit
import FirebaseStorage

public class LY_Lists_Custom_Detail_Description_ViewController : LY_Lists_Detail_Description_ViewController {
	
	public var updateHandler:(()->Void)?
	override public var list:LY_List? {
		
		didSet {
			
			let state = !(list?.description?.isEmpty ?? true)
			placeholderView.isHidden = state
			contentStackView.isHidden = !state
			
			let pictureState = list?.pictureUrl?.isEmpty ?? true
			addPictureButton.isHidden = !pictureState
			editPictureButton.isHidden = pictureState
			
			textView.attributedText = list?.description?.rtfAttributedString
		}
	}
	private var speechButtonTimer:Timer?
	private lazy var speechButton:LY_Button = {
		
		$0.style = .transparent
		$0.snp.removeConstraints()
		$0.showTouchEffect = false
		$0.image = UIImage(systemName: "mic")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.snp.makeConstraints { make in
			make.size.equalTo(2*UI.Margins)
		}
		return $0
		
	}(LY_Button() { [weak self] button in
		
		if self?.speechRecognizer.isRunning ?? true {
			
			self?.speechRecognizer.stop()
			
			button?.style = .transparent
			button?.isDelete = false
			button?.image = UIImage(systemName: "mic")?.applyingSymbolConfiguration(.init(scale: .small))
			
			self?.stopSpeechButtonTimer()
		}
		else {
			
			self?.speechRecognizer.start(true, { [weak self] status in
				
				if status {
					
					button?.style = .solid
					button?.isDelete = true
					button?.image = UIImage(systemName: "mic.slash")?.applyingSymbolConfiguration(.init(scale: .small))
					
					button?.pulse()
					
					self?.stopSpeechButtonTimer()
					self?.speechButtonTimer = .scheduledTimer(withTimeInterval: 2.0, repeats: true, block: { _ in
						
						button?.pulse()
					})
				}
			})
		}
	})
	private lazy var speechRecognizer:LY_SpeechRecognizer = {
		
		$0.handler = { [weak self] string in
			
			self?.textView.text = [self?.textView.text,string].compactMap({ $0 }).joined(separator: " ")
			self?.textView.didChangeEditing?(self?.textView)
		}
		return $0
		
	}(LY_SpeechRecognizer())
	private lazy var ocrButton:LY_Button = {
		
		$0.style = .transparent
		$0.snp.removeConstraints()
		$0.showTouchEffect = false
		$0.image = UIImage(systemName: "doc.viewfinder")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins/2, vertical: UI.Margins/3)
		return $0
		
	}(LY_Button() { [weak self] button in
		
		let ocr:LY_OCR = .init()
		ocr.handler = { [weak self] strings in
			
			if let strings = strings, strings.allSatisfy({ !$0.isEmpty }) {
				
				self?.textView.text.append(strings.compactMap({ $0 }).joined(separator: " "))
				self?.textView.didChangeEditing?(self?.textView)
			}
		}
		
		let alertController :LY_Alert_Controller = .init()
		alertController.title = String(key: "ocr.placeholder.title")
		alertController.add(UIImage(named: "placeholder_ocr"))
		
		let cameraButton:LY_Button = alertController.addButton(title: String(key: "ocr.placeholder.camera.button")) { [weak self] _ in
			
			alertController.close {
				
				ocr.present(.camera)
			}
		}
		cameraButton.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
		cameraButton.isPrimary = false
		
		let libraryButton:LY_Button = alertController.addButton(title: String(key: "ocr.placeholder.library.button")) { [weak self] _ in
			
			alertController.close {
				
				ocr.present(.photoLibrary)
			}
		}
		libraryButton.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
		libraryButton.isPrimary = false
		alertController.present()
	})
	private lazy var saveBarButtonItem:UIBarButtonItem = .init(systemItem: .save, primaryAction: .init(handler: { [weak self] _ in
		
		self?.save()
	}))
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
	private lazy var textView:LY_TextView = {
		
		$0.didBeginEditing = { [weak self] _ in
			
			UIView.animate {
				
				self?.imageView.isHidden = true
				self?.imageView.alpha = 0.0
				self?.imageView.superview?.layoutIfNeeded()
			}
		}
		$0.didEndEditing = { [weak self] _ in
			
			UIView.animate {
				
				self?.imageView.isHidden = self?.list?.pictureUrl?.isEmpty ?? true
				self?.imageView.alpha = self?.imageView.isHidden ?? true ? 0.0 : 1.0
				self?.imageView.superview?.layoutIfNeeded()
			}
		}
		$0.didChangeEditing = { [weak self] textView in
			
			self?.saveBarButtonItem.isEnabled = true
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
	private lazy var addPictureButton:LY_Button = {
		
		let libraryState = UIImagePickerController.isSourceTypeAvailable(.photoLibrary)
		let cameraState = UIImagePickerController.isSourceTypeAvailable(.camera)
		$0.isHidden = !libraryState && !cameraState
		$0.image = UIImage(systemName: "photo")
		$0.snp.remakeConstraints { make in
			make.height.equalTo(4*UI.Margins)
		}
		$0.style = .tinted
		return $0
		
	}(LY_Button(String(key: "list.description.picture.button")) { [weak self] _ in
		
		self?.promptImageAlert()
	})
	private lazy var editPictureButton:LY_Button = {
		
		$0.style = .transparent
		$0.snp.removeConstraints()
		$0.showTouchEffect = false
		$0.image = UIImage(systemName: "photo")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.configuration?.contentInsets = .init(horizontal: UI.Margins/2, vertical: UI.Margins/3)
		return $0
		
	}(LY_Button() { [weak self] _ in
		
		self?.promptImageAlert()
	})
	private lazy var contentStackView:UIStackView = {
		
		$0.axis = .vertical
		$0.spacing = UI.Margins
		return $0
		
	}(UIStackView(arrangedSubviews: [imageView,addPictureButton,textView]))
	
	deinit {
		
		stopSpeechButtonTimer()
	}
	
	private func stopSpeechButtonTimer() {
		
		speechButtonTimer?.invalidate()
		speechButtonTimer = nil
	}
	
	public override func loadView() {
		
		super.loadView()
		
		saveBarButtonItem.isEnabled = false
		navigationItem.rightBarButtonItems = [saveBarButtonItem, .init(customView: ocrButton), .init(customView: speechButton),.init(customView: editPictureButton)]
		
		view.insertSubview(contentStackView, at: 0)
		contentStackView.snp.makeConstraints { make in
			make.edges.equalTo(view.safeAreaLayoutGuide).inset(UI.Margins)
		}
		
		placeholderView.isCentered = true
		placeholderView.title = String(key: "placeholder.empty.title")
		placeholderView.image = UIImage(named: "placeholder_empty")
		placeholderView.addLabel(["placeholder.empty.content","list.description.placeholder"].map({ String(key: $0) }).joined(separator: " "))
		placeholderView.addButton(String(key: "list.description.placeholder.button")) { [weak self] _ in
			
			self?.placeholderView.isHidden = true
			self?.contentStackView.isHidden = false
			self?.textView.becomeFirstResponder()
			
			let attributes:[NSAttributedString.Key: Any] = [.font: Fonts.Content.Title.H3]
			self?.textView.attributedText = NSAttributedString(string: self?.list?.name ?? "", attributes: attributes)
			self?.textView.typingAttributes = attributes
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
	
	private func save() {
		
		if let attributedText = textView.attributedText {
			
			if let rtfData = try?attributedText.data(from: .init(location: 0, length: attributedText.length), documentAttributes: [.documentType: NSAttributedString.DocumentType.rtf]) {
				
				if let rtfString = String(data: rtfData, encoding: .utf8) {
					
					let alertController = LY_Alert_Controller.presentLoading()
					
					list?.description = rtfString
					list?.updateCustom({ [weak self] error in
						
						self?.updateHandler?()
						
						alertController.close { [weak self] in
							
							if let error = error {
								
								LY_Alert_Controller.present(error)
							}
							else {
								
								self?.updateHandler?()
								self?.navigationItem.rightBarButtonItem = nil
								self?.dismiss()
							}
						}
					})
				}
			}
		}
	}
	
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
}

extension LY_Lists_Custom_Detail_Description_ViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
	
	public func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
		
		picker.presentingViewController?.dismiss(animated: true, completion: nil)
	}
	
	public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
		
		picker.presentingViewController?.dismiss(animated: true, completion: nil)
		
		let image = (info[.originalImage] as? UIImage)?.scalePreservingAspectRatio(targetSize: .init(width: 150, height: 150))
		
		if let data = image?.png(), let id = list?.id {
			
			let listImgReference = Storage.storage().reference().child("list_pictures").child("\(id).png")
			
			addPictureButton.isLoading = true
			editPictureButton.isLoading = true
			
			listImgReference.putData(data, metadata: nil) { [weak self] _, error in
				
				self?.addPictureButton.isLoading = false
				self?.editPictureButton.isLoading = false
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
				else {
					
					self?.addPictureButton.isLoading = true
					self?.editPictureButton.isLoading = true
					
					listImgReference.downloadURL() { [weak self] url, error in
						
						self?.addPictureButton.isLoading = false
						self?.editPictureButton.isLoading = false
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
						}
						else if let url = url {
							
							self?.list?.pictureUrl = url.absoluteString
							
							self?.addPictureButton.isLoading = true
							self?.editPictureButton.isLoading = true
							
							self?.list?.updateCustom() { [weak self] error in
								
								self?.addPictureButton.isLoading = false
								self?.editPictureButton.isLoading = false
								
								if let error = error {
									
									LY_Alert_Controller.present(error)
								}
								else {
									
									self?.list = self?.list
								}
							}
						}
					}
				}
			}
		}
	}
}
