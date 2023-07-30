//
//  LY_Authorizations.swift
//  ListYa
//
//  Created by BLIN Michael on 24/06/2022.
//

import Foundation
import UIKit
import AVFoundation
import Speech
import Photos
import UserNotifications

public class LY_Authorizations : NSObject {
	
	public enum Style : String {
		
		case micro = "NSMicrophoneUsageDescription"
		case vocal = "NSSpeechRecognitionUsageDescription"
		case camera = "NSCameraUsageDescription"
		case photoLibrary = "NSPhotoLibraryUsageDescription"
		case notifications = ""
	}
	
	public static let shared:LY_Authorizations = .init()
	
	public func askIfNeeded(_ authorization:LY_Authorizations.Style, _ completion:((Bool)->Void)?) {
		
		if authorization == .micro {
			
			let status = AVAudioSession.sharedInstance().recordPermission
			
			if status == .granted {
				
				completion?(true)
			}
			else if status == .denied {
				
				promptDeniedAlert(authorization)
				completion?(false)
			}
			else{
				
				promptAuthorizationAlert(authorization, completion)
			}
		}
		else if authorization == .vocal {
			
			let status = SFSpeechRecognizer.authorizationStatus()
			
			if status == .authorized {
				
				completion?(true)
			}
			else if status == .denied {
				
				promptDeniedAlert(authorization)
				completion?(false)
			}
			else{
				
				promptAuthorizationAlert(authorization, completion)
			}
		}
		else if authorization == .camera {
			
			let status = AVCaptureDevice.authorizationStatus(for: .video)
			
			if status == .authorized {
				
				completion?(true)
			}
			else if status == .denied {
				
				promptDeniedAlert(authorization)
				completion?(false)
			}
			else{
				
				promptAuthorizationAlert(authorization, completion)
			}
		}
		else if authorization == .photoLibrary {
			
			let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
			
			if status == .authorized {
				
				completion?(true)
			}
			else if status == .denied {
				
				promptDeniedAlert(authorization)
				completion?(false)
			}
			else{
				
				promptAuthorizationAlert(authorization, completion)
			}
		}
		else if authorization == .notifications {
			
			UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
				
				DispatchQueue.main.async { [weak self] in
					
					if settings.authorizationStatus == .authorized {
						
						completion?(true)
					}
					else if settings.authorizationStatus == .denied {
						
						self?.promptDeniedAlert(authorization)
						completion?(false)
					}
					else{
						
						self?.promptAuthorizationAlert(authorization, completion)
					}
				}
			}
		}
	}
	
	private func promptAuthorizationAlert(_ authorization:LY_Authorizations.Style, _ completion:((Bool)->Void)?) {
		
		if authorization == .micro {
			
			AVAudioSession.sharedInstance().requestRecordPermission({ [weak self] status in
				
				DispatchQueue.main.async { [weak self] in
					
					if !status {
						
						self?.promptDeniedAlert(authorization)
					}
					
					completion?(status)
				}
			})
		}
		else if authorization == .vocal {
			
			SFSpeechRecognizer.requestAuthorization { [weak self] status in
				
				DispatchQueue.main.async { [weak self] in
					
					if status != .authorized {
						
						self?.promptDeniedAlert(authorization)
					}
					
					completion?(status == .authorized)
				}
			}
		}
		else if authorization == .camera {
			
			AVCaptureDevice.requestAccess(for: .video) { [weak self] status in
				
				DispatchQueue.main.async { [weak self] in
					
					if !status {
						
						self?.promptDeniedAlert(authorization)
					}
					
					completion?(status)
				}
			}
		}
		else if authorization == .photoLibrary {
			
			PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] status in
				
				DispatchQueue.main.async { [weak self] in
					
					if status != .authorized {
						
						self?.promptDeniedAlert(authorization)
					}
					
					completion?(status == .authorized)
				}
			}
		}
		else if authorization == .notifications {
			
			LY_Notifications.shared.requestAuthorization { [weak self] status in
				
				if !status {
					
					self?.promptDeniedAlert(authorization)
				}
				
				completion?(status)
			}
		}
		
//		let alertController:LY_Alert_Controller = .init()
//		alertController.title = String(key: "authorizations.ask.alert.title")
//		alertController.add(UIImage(named: "placeholder_ask"))
//
//		if authorization == .notifications {
//
//			alertController.add(String(key: "authorizations.ask.alert.notifications"))
//		}
//		else {
//
//			alertController.add(Bundle.main.object(forInfoDictionaryKey: authorization.rawValue) as? String)
//		}
//
//		alertController.addButton(title: String(key: "authorizations.ask.alert.button")) { [weak self] _ in
//
//			alertController.close() { [weak self] in
//
//				if authorization == .micro {
//
//					AVAudioSession.sharedInstance().requestRecordPermission({ [weak self] status in
//
//						DispatchQueue.main.async { [weak self] in
//
//							if !status {
//
//								self?.promptDeniedAlert(authorization)
//							}
//
//							completion?(status)
//						}
//					})
//				}
//				else if authorization == .vocal {
//
//					SFSpeechRecognizer.requestAuthorization { [weak self] status in
//
//						DispatchQueue.main.async { [weak self] in
//
//							if status != .authorized {
//
//								self?.promptDeniedAlert(authorization)
//							}
//
//							completion?(status == .authorized)
//						}
//					}
//				}
//				else if authorization == .camera {
//
//					AVCaptureDevice.requestAccess(for: .video) { [weak self] status in
//
//						DispatchQueue.main.async { [weak self] in
//
//							if !status {
//
//								self?.promptDeniedAlert(authorization)
//							}
//
//							completion?(status)
//						}
//					}
//				}
//				else if authorization == .photoLibrary {
//
//					PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] status in
//
//						DispatchQueue.main.async { [weak self] in
//
//							if status != .authorized {
//
//								self?.promptDeniedAlert(authorization)
//							}
//
//							completion?(status == .authorized)
//						}
//					}
//				}
//				else if authorization == .notifications {
//
//					LY_Notifications.shared.requestAuthorization { [weak self] status in
//
//						if !status {
//
//							self?.promptDeniedAlert(authorization)
//						}
//
//						completion?(status)
//					}
//				}
//			}
//		}
//		alertController.backgroundView.isUserInteractionEnabled = false
//		alertController.present()
	}
	
	private func promptDeniedAlert(_ authorization:LY_Authorizations.Style) {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = String(key: "authorizations.denied.alert.title")
		alertController.add(UIImage(named: "placeholder_error"))
		
		if authorization == .notifications {
			
			alertController.add(String(key: "authorizations.ask.alert.notifications"))
		}
		else {
			
			alertController.add(Bundle.main.object(forInfoDictionaryKey: authorization.rawValue) as? String)
		}
		
		alertController.add(String(key: "authorizations.denied.alert.content"))
		
		if let url = URL(string: UIApplication.openSettingsURLString), UIApplication.shared.canOpenURL(url) {
			
			alertController.addButton(title: String(key: "authorizations.denied.alert.button")) { _ in
				
				alertController.close() {
					
					UIApplication.shared.open(url)
				}
			}
		}
		alertController.addCancelButton()
		alertController.present()
	}
}
