//
//  LY_Lists_Inspirations_Detail_Description_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 05/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Inspirations_Detail_Description_ViewController : LY_Lists_Detail_Description_ViewController {
	
	public override func update(_ completion: ((Error?) -> Void)?) {
	
		super.update { [weak self] _ in
			
			self?.list?.updateInspirations(completion)
		}
	}
}
