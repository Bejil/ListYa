//
//  LY_User.swift
//  ListYa
//
//  Created by BLIN Michael on 22/05/2023.
//

import Foundation
import Firebase
import FirebaseFirestore
import FirebaseFirestoreSwift
import FirebaseStorage

public class LY_User : Codable {
	
	static public var current:LY_User?
	@DocumentID public var id: String?
	public var uid:String?
	public var displayName:String?
	public var pictureUrl:String?
	public var isAdmin:Bool = false
	public var consumables:[LY_List.Consumable] = .init()
}

extension LY_User {
	
	public static func get(_ uid:String?, _ completion:((LY_User?,Error?)->Void)?) {
		
		Firestore.firestore().collection("users").whereField("uid", isEqualTo: uid ?? "").getDocuments { querySnapshot, error in
			
			if let user = querySnapshot?.documents.compactMap({ try?$0.data(as: LY_User.self) }).first {
				
				LY_User.current = user
				completion?(user,error)
			}
			else {
				
				let user:LY_User = .init()
				user.uid = LY_Account.shared.user?.uid
				user.save { error in
					
					if let error = error {
						
						completion?(nil,error)
					}
					else {
						
						LY_User.current = user
						completion?(user,error)
					}
				}
			}
		}
	}
	
	public func save(_ completion:((Error?)->Void)?) {
		
		do {
			
			let documentReference = try Firestore.firestore().collection("users").addDocument(from: self)
			id = documentReference.documentID
			LY_User.current = self
			completion?(nil)
		}
		catch {
			
			completion?(error)
		}
	}
	
	public func update(_ completion:((Error?)->Void)?) {
		
		var uniqueObjects = [String: LY_List.Consumable]()
		
		consumables.forEach({
			
			if let name = $0.name {
				
				if let existing = uniqueObjects[name] {
					
					uniqueObjects[name]?.usageCount = (uniqueObjects[name]?.usageCount ?? 0) + ($0.usageCount ?? 0)
					
				} else {
					
					uniqueObjects[name] = $0
				}
			}
		})
		
		consumables = Array(uniqueObjects.values)
		
		let docRef = Firestore.firestore().collection("users").document(id ?? "")
		try?docRef.setData(from: self) { error in
			
			if error == nil {
				
				LY_User.current = self
			}
			
			completion?(error)
		}
	}
	
	public static func update(displayName:String?, _ completion:((Error?)->Void)?) {
		
		LY_User.get(LY_Account.shared.user?.uid) { user, error in
			
			if let user = user {
				
				user.displayName = displayName
				user.update(completion)
			}
		}
	}
	
	public static func update(profilePicture:UIImage?, _ completion:((Error?)->Void)?) {
		
		if let data = profilePicture?.png(), let uid = LY_Account.shared.user?.uid {
			
			let profileImgReference = Storage.storage().reference().child("profile_pictures").child("\(uid).png")
			
			profileImgReference.putData(data, metadata: nil) { _, error in
				
				if let error = error {
					
					completion?(error)
				}
				else {
					
					profileImgReference.downloadURL() { url, error in
						
						if let error = error {
							
							completion?(error)
						}
						else if let url = url{
							
							LY_User.get(LY_Account.shared.user?.uid) { user, error in
								
								if let user = user {
									
									user.pictureUrl = url.absoluteString
									user.update(completion)
								}
							}
						}
					}
				}
			}
		}
	}
}
