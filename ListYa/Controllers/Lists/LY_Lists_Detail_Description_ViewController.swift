//
//  LY_Lists_Detail_Description_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 11/05/2023.
//

import Foundation
import UIKit
import Alamofire
import AlamofireImage

public class LY_Lists_Detail_Description_ViewController : LY_ViewController {
	
	public var list:LY_List? {
		
		didSet {
			
			navigationItem.title = list?.fullName
			
			if let pictureUrl = list?.pictureUrl {
				
				imageView.isHidden = false
			
				imageView.showLoadingIndicatorView()
				
				AF.request(pictureUrl).responseImage { [weak self] response in
					
					self?.imageView.dismissLoadingIndicatorView()
					
					if let image = response.value {
						
						self?.imageView.image = image
					}
				}
			}
			else {
				
				imageView.isHidden = true
			}
		}
	}
	public lazy var imageView:UIImageView = {
		
		$0.contentMode = .scaleAspectFill
		$0.layer.masksToBounds = true
		$0.layer.cornerRadius = UI.CornerRadius
		$0.backgroundColor = Colors.Content.Text.withAlphaComponent(0.1)
		$0.snp.makeConstraints { make in
			make.height.equalTo(200)
		}
		return $0
		
	}(UIImageView())
	
	public override func loadView() {
		
		super.loadView()
		
		isModal = true
		
		placeholderView.isCentered = false
	}
}
