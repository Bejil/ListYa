//
//  LY_AlertView.swift
//  ListYa
//
//  Created by BLIN Michael on 21/03/2023.
//

import Foundation
import UIKit
import SPAlert

public class LY_AlertView {
	
	public static func present(title:String? = nil, message:String? = nil, icon:UIImage? = nil, preset:SPAlertIconPreset? = nil, completion:(()->Void)? = nil) {
		
		var lc_preset:SPAlertIconPreset = preset ?? .done
		
		if let icon = icon {
			
			lc_preset = .custom(icon)
		}
		
		let alert:SPAlertView = SPAlertView(title: title ?? "", message: message, preset: lc_preset)
		alert.layout.margins = .init(top: UI.Margins, left: UI.Margins, bottom: UI.Margins, right: UI.Margins)
		alert.layout.spaceBetweenIconAndTitle = UI.Margins/2
		alert.present(haptic: .success, completion: completion)
	}
}
