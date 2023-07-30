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
				
				let tag:LY_Tag = .init()
				tag.text = consumable.fullName
				tag.actionHandler = { [weak self] tag in
					
					if let tag = tag {
						
						self?.consumables.removeAll(where: { $0.fullName == tag.text })
						self?.tagsView.delete(tag)
					}
				}
				self?.tagsView.add(tag)
				
				UIApplication.feedBack(.Success)
				
				self?.validateButton?.isHidden = false
			})
			
//			let chatCompletion:LY_ChatGPT.ChatCompletions = .init()
//
//			let systemMessage:LY_ChatGPT.ChatCompletions.Message = .init()
//			systemMessage.role = .System
//			systemMessage.content = """
//Je vais te donner du texte brut d'une analyse OCR.
//Tu dois repérer les éléments qui constituent une liste ou une énumération.
//Tu dois les analyser et les décomposer.
//Tu ne dois répondre que par un fichier JSON qui a ce format : [{"name":"nom de l'élément","quantity":1,"unit":"unité de mesure"}].
//Name doit être une string.
//Quantity doit être un entier.
//Unit doit être une string.
//"""
//
//			let userMessage:LY_ChatGPT.ChatCompletions.Message = .init()
//			userMessage.role = .User
//			userMessage.content = strings?.compactMap({ $0 }).joined(separator: ",")
//
//			let alertController = LY_Alert_Controller.presentLoading()
//			alertController.title = String(key: "ocr.loading.title")
//
//			chatCompletion.send([systemMessage,userMessage]) { [weak self] error, output in
//
//				alertController.close() {
//
//					if let error = error {
//
//						LY_Alert_Controller.present(error)
//					}
//					else {
//
//						struct LocalConsumable : Codable {
//
//							var name:String?
//							var quantity:Int?
//							var unit:String?
//						}
//
//						if let data = output?.choices.first?.message?.content?.data(using: .utf8),
//						   let consumables = try?JSONDecoder().decode([LocalConsumable].self, from: data).compactMap({
//
//							   let consumable:LY_List.Consumable = .init()
//							   consumable.name = $0.name
//							   consumable.quantity = $0.quantity
//							   consumable.unit = $0.unit
//							   return consumable
//
//						   }), !consumables.isEmpty {
//
//							consumables.forEach({ consumable in
//
//								self?.consumables.append(consumable)
//
//								let tag:LY_Tag = .init()
//								tag.text = consumable.fullName
//								tag.actionHandler = { [weak self] tag in
//
//									if let tag = tag {
//
//										self?.consumables.removeAll(where: { $0.fullName == tag.text })
//										self?.tagsView.delete(tag)
//									}
//								}
//								self?.tagsView.add(tag)
//
//								UIApplication.feedBack(.Success)
//
//								self?.validateButton?.isHidden = false
//							})
//						}
//						else {
//
//							LY_Alert_Controller.present(LY_Error(String(key: "ocr.empty.error")))
//						}
//					}
//				}
//			}
		}
		return $0
		
	}(LY_OCR())
	private var consumables:[LY_List.Consumable] = .init()
	private var tagsView:LY_TagsView = {
		
		$0.isCentered = true
		$0.tagImage = UIImage(systemName: "xmark.circle.fill")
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
