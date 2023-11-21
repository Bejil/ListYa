//
//  LY_List_Persons_StackView.swift
//  ListYa
//
//  Created by BLIN Michael on 21/11/2023.
//

import Foundation
import UIKit

public class LY_List_Persons_StackView : UIStackView {
	
	public var list:LY_List? {
		
		didSet {
			
			update()
		}
	}
	public var isEditing:Bool = false {
		
		didSet {
			
			update()
		}
	}
	private lazy var label:LY_Label = {
		
		$0.setContentCompressionResistancePriority(.init(1000), for: .vertical)
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-3)
		$0.textAlignment = .center
		return $0
		
	}(LY_Label())
	public lazy var stepper:LY_Stepper = {
		
		$0.setContentHuggingPriority(.init(1000), for: .horizontal)
		$0.transform = .init(scaleX: 0.9, y: 0.9)
		return $0
		
	}(LY_Stepper())
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		axis = .vertical
		spacing = UI.Margins/2
		addArrangedSubview(label)
		addArrangedSubview(stepper)
	}
	
	required init(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	private func update() {
		
		let personsNumber = list?.persons ?? 0
		let personsString = personsNumber == 0 ? String(key: "list.persons.unknown") : "\(personsNumber)"
		
		stepper.value = Double(list?.persons ?? 0)
		stepper.isHidden = !isEditing
		
		label.text = [personsString,stepper.isHidden ? "\n" : nil,String(key: "list.persons.label")].compactMap({ $0 }).joined(separator: " ")
		
		if stepper.isHidden {
			
			label.set(font:Fonts.Content.Title.H3, color: personsNumber == 0 ? Colors.Content.Text.withAlphaComponent(0.5) : Colors.Primary, string: personsString)
		}
	}
}
