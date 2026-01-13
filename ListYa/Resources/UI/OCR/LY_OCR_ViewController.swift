//
//  LY_OCR_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 29/03/2023.
//

import Foundation
import UIKit

public class LY_OCR_ViewController : LY_ViewController {
	
	public var handler:(([LY_List.Consumable]?)->Void)?
	public lazy var ocr:LY_OCR = {
		
		$0.handler = { [weak self] strings in
			
			strings?.compactMap({ LY_Recipe_WordTagger.shared.consumable($0) }).forEach({ consumable in
				
				self?.consumables.append(consumable)
				
				let tag:LY_TagsView.Item = .init()
				tag.title = consumable.fullName
				
				let imageView:LY_ImageView = .init(image: UIImage(systemName: "xmark.circle.fill"))
				imageView.tintColor = .white
				imageView.contentMode = .scaleAspectFit
				imageView.snp.makeConstraints { make in
					make.size.equalTo(1.5*UI.Margins)
				}
				tag.leftView = imageView
				
				tag.handler = { [weak self] _, item, _ in
					
					if let item = item {
						
						self?.consumables.removeAll(where: { $0.fullName == item.title })
						self?.tagsView.delete(tag)
					}
				}
				self?.tagsView.add(tag)
				
				UIApplication.feedBack(.Success)
				
				self?.validateButton?.isHidden = false
			})
		}
		return $0
		
	}(LY_OCR())
	private var consumables:[LY_List.Consumable] = .init()
	private lazy var tagsView:LY_TagsView = {
		
		$0.isCentered = true
		return $0
		
	}(LY_TagsView())
	private var validateButton:LY_Button?
	
	public override func loadView() {
		
		super.loadView()
		
		let imageView:UIImageView = .init(image: UIImage(named: "view_background"))
		imageView.contentMode = .scaleAspectFill
		imageView.tintColor = Colors.Content.Text.withAlphaComponent(0.025)
		view.insertSubview(imageView, belowSubview: placeholderView)
		imageView.snp.makeConstraints { make in
			make.size.equalToSuperview()
		}
		
		let closeButton:UIButton = .init(type: .close)
		closeButton.addAction(.init(handler: { [weak self] _ in
			
			self?.dismiss()
			
		}), for: .touchUpInside)
		view.addSubview(closeButton)
		closeButton.snp.makeConstraints { make in
			make.top.left.equalTo(view.safeAreaLayoutGuide).inset(UI.Margins)
		}
		
		placeholderView.title = String(key: "ocr.placeholder.title")
		placeholderView.image = UIImage(named: "placeholder_ocr")
		placeholderView.contentStackView.addArrangedSubview(tagsView)
		placeholderView.addLabel(String(key: "ocr.placeholder.label"))
		
		let cameraButton:LY_Button = .init(String(key: "ocr.placeholder.camera.button")) { [weak self] _ in
			
			self?.ocr.present(.camera)
		}
		cameraButton.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
		cameraButton.isPrimary = false
		
		let libraryButton:LY_Button = .init(String(key: "ocr.placeholder.library.button")) { [weak self] _ in
			
			self?.ocr.present(.photoLibrary)
		}
		libraryButton.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
		libraryButton.isPrimary = false
		
		let stackView:UIStackView = .init(arrangedSubviews: [cameraButton,libraryButton])
		stackView.axis = .horizontal
		stackView.spacing = UI.Margins
		stackView.alignment = .center
		placeholderView.contentStackView.addArrangedSubview(stackView)
		
		validateButton = placeholderView.addButton(String(key: "ocr.placeholder.button")) { [weak self] _ in
			
			self?.dismiss(animated: true) { [weak self] in
				
				self?.handler?(self?.consumables)
			}
		}
		validateButton?.isHidden = true
	}
}
