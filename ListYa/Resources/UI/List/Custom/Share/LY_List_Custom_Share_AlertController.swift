//
//  LY_List_Custom_Share_AlertController.swift
//  ListYa
//
//  Created by BLIN Michael on 22/05/2023.
//

import Foundation
import UIKit

public class LY_List_Custom_Share_AlertController : LY_Alert_Controller {
	
	public var list:LY_List?
	
	public override func loadView() {
		
		super.loadView()
		
		title = String(key: "list.share.alert.title")
		add(UIImage(named: "placeholder_share"))
		add(String(key: "list.share.alert.content"))
		
		let synchSwitch:LY_Switch = .init()
		synchSwitch.isOn = true
		
		let stackView:UIStackView = .init(arrangedSubviews: [synchSwitch,LY_Label(String(key: "list.share.alert.synch"))])
		stackView.axis = .horizontal
		stackView.spacing = UI.Margins
		stackView.alignment = .center
		add(stackView)
		
		addButton(title: String(key: "list.share.alert.button")) { [weak self] _ in
			
			self?.close { [weak self] in
				
				if let url = self?.list?.getShareUrl(synchSwitch.isOn) {
					
					UI.MainController.present(UIActivityViewController(activityItems: [url], applicationActivities: nil), animated: true, completion: nil)
				}
			}
		}
		addCancelButton()
	}
}
