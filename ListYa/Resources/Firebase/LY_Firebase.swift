//
//  LY_Firebase.swift
//  ListYa
//
//  Created by BLIN Michael on 10/05/2023.
//

import Foundation
import FirebaseCore
import GoogleSignIn

public class LY_Firebase {
	
	public static let shared:LY_Firebase = .init()
	
	public func start() {
		
		FirebaseApp.configure()
	}
	
	public func handle(_ url:URL) -> Bool {
		
		return GIDSignIn.sharedInstance.handle(url)
	}
}
