//
//  LY_OCR.swift
//  ListYa
//
//  Created by BLIN Michael on 25/05/2023.
//

import Foundation
import UIKit
import UniformTypeIdentifiers
import Vision
import Mantis

public class LY_OCR : NSObject {
	
	public var handler:(([String]?)->Void)?
	
	public func present(_ sourceType:UIImagePickerController.SourceType) {
		
		LY_Authorizations.shared.askIfNeeded(sourceType == .camera ? .camera : .photoLibrary) { [weak self] status in
			
			if status {
				
				let imagePickerController:UIImagePickerController = .init()
				imagePickerController.navigationController?.navigationBar.tintColor = Colors.Primary
				imagePickerController.delegate = self
				imagePickerController.sourceType = sourceType
				imagePickerController.mediaTypes = [UTType.image.identifier]
				UI.MainController.present(imagePickerController, animated: true)
			}
		}
	}
	
	private func ocr(_ image:UIImage) {
		
		if let cgImage = image.cgImage {
			
			let request = VNRecognizeTextRequest() { [weak self] request, error in
				
				DispatchQueue.main.async { [weak self] in
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						if request.results?.isEmpty ?? true {
							
							LY_Alert_Controller.present(LY_Error(String(key: "ocr.error.empty")))
						}
						else {
							
							let array = request.results?.compactMap({ $0 as? VNRecognizedTextObservation }).compactMap({ $0.topCandidates(1) }).reduce([], +)
							self?.handler?(array?.compactMap({ $0.string }))
						}
					}
				}
			}
			request.recognitionLevel = .accurate
			request.recognitionLanguages = ["fr-FR"]
			
			var orientation:CGImagePropertyOrientation = .right
			switch image.imageOrientation {
			case .up: orientation = .up
			case .upMirrored: orientation = .upMirrored
			case .down: orientation = .down
			case .downMirrored: orientation = .downMirrored
			case .left: orientation = .left
			case .leftMirrored: orientation = .leftMirrored
			case .right: orientation = .right
			case .rightMirrored: orientation = .rightMirrored
			@unknown default:
				orientation = .right
			}
			
			let requests = [request]
			let imageRequestHandler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
			
			DispatchQueue.global(qos: .userInitiated).async {
				
				do {
					
					try imageRequestHandler.perform(requests)
				}
				catch let error {
					
					LY_Alert_Controller.present(error)
				}
			}
		}
	}
}

extension LY_OCR : UIImagePickerControllerDelegate, UINavigationControllerDelegate {
	
	public func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
		
		picker.presentingViewController?.dismiss(animated: true)
	}
	
	public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
		
		picker.presentingViewController?.dismiss(animated: true, completion: { [weak self] in
			
			if let image = info[.originalImage] as? UIImage {

				let alertController:LY_Alert_Controller = .init()
				alertController.title = String(key: "ocr.crop.alert.title")
				alertController.add(image)
				alertController.add(String(key: "ocr.crop.alert.content"))
				alertController.addButton(title: String(key: "ocr.crop.alert.button")) { [weak self] _ in

					alertController.close() { [weak self] in
						
						let viewController = Mantis.cropViewController(image: image)
						viewController.modalPresentationStyle = .fullScreen
						viewController.delegate = self
						UI.MainController.present(viewController, animated: true)
					}
				}
				alertController.addCancelButton()
				alertController.dismissHandler = { [weak self] in

					self?.ocr(image)
				}
				alertController.present()
			}
		})
	}
}

extension LY_OCR : CropViewControllerDelegate {
	
	public func cropViewControllerDidFailToCrop(_ cropViewController: Mantis.CropViewController, original: UIImage) {
		
	}
	
	public func cropViewControllerDidBeginResize(_ cropViewController: Mantis.CropViewController) {
		
	}
	
	public func cropViewControllerDidEndResize(_ cropViewController: Mantis.CropViewController, original: UIImage, cropInfo: Mantis.CropInfo) {
		
	}
	
	public func cropViewControllerDidCrop(_ cropViewController: Mantis.CropViewController, cropped: UIImage, transformation: Mantis.Transformation, cropInfo: Mantis.CropInfo) {
		
		cropViewController.dismiss(animated: true) { [weak self] in
			
			self?.ocr(cropped)
		}
	}
	
	public func cropViewControllerDidCancel(_ cropViewController: Mantis.CropViewController, original: UIImage) {
		
		cropViewController.dismiss(animated: true) { [weak self] in
			
			self?.ocr(original)
		}
	}
}
