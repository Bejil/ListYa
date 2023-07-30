//
//  LY_Lists_Inspirations_Detail_Description_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 05/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Inspirations_Detail_Description_ViewController : LY_Lists_Detail_Description_ViewController {
	
	override public var list:LY_List? {
		
		didSet {
			
			if let description = list?.description, !description.isEmpty {
				
				label.attributedText = list?.description?.rtfAttributedString
			}
			else {
				
				label.text = String(key: "list.description.placeholder")
			}
		}
	}
	private lazy var label:LY_Label = .init()
	
	public override func loadView() {
		
		super.loadView()
		
		placeholderView.contentStackView.addArrangedSubview(imageView)
		placeholderView.contentStackView.addArrangedSubview(label)
	}
}
