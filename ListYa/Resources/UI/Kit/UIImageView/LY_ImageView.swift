//
//  LY_ImageView.swift
//  ListYa
//
//  Created by BLIN Michael on 23/10/2023.
//

import Foundation
import UIKit
import Alamofire
import AlamofireImage

public class LY_ImageView : UIImageView {
	
	public var url:String? {
		
		didSet {
			
			image = nil
			
			if let url = url, !url.isEmpty {
				
				showLoadingIndicatorView()
				
				AF.request(url).validate().responseImage { [weak self] (response) in
					
					self?.dismissLoadingIndicatorView()
					
					if case .success(let image) = response.result {
						
						self?.image = image
					}
				}
			}
		}
	}
}
