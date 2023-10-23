//
//  LY_Lists_Detail_Description_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 11/05/2023.
//

import Foundation
import UIKit
import Alamofire

public class LY_Lists_Detail_Description_ViewController : LY_ViewController {
	
	public var list:LY_List? {
		
		didSet {
			
			navigationItem.title = list?.fullName
			imageView.url = list?.pictureUrl
			imageView.isHidden = imageView.url?.isEmpty ?? true
		}
	}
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
	
	public override func loadView() {
		
		super.loadView()
		
		isModal = true
		
		placeholderView.isCentered = false
	}
}
