//
//  LY_List_Custom_Consumable_Stepper.swift
//  ListYa
//
//  Created by BLIN Michael on 22/03/2023.
//

import Foundation
import UIKit

public class LY_List_Custom_Consumable_Stepper: UIControl {
	
	private lazy var units:[LY_List.Consumable.Unit] = LY_List.Consumable.Unit.all ?? []
	public var consumable:LY_List.Consumable? {
		
		didSet {
			
			value = consumable?.quantity ?? minValue
			updateSegmentedControl()
			updateMoreMenu()
			update()
		}
	}
	public var handler:((LY_List.Consumable?)->Void)?
	private lazy var segmentedControl:LY_SegmentedControl = {
		
		$0.setContentHuggingPriority(.defaultLow, for: .horizontal)
		$0.addAction(.init(handler: { [weak self] _ in
			
			if let selectedIndex = self?.segmentedControl.selectedSegmentIndex {
				
				self?.consumable?.unit = self?.units[selectedIndex]
				self?.updateMoreMenu()
			}
			
		}), for: .valueChanged)
		return $0
		
	}(LY_SegmentedControl(items: units.prefix(6).compactMap({
		
		if let subtitle = $0.subtitle, !subtitle.isEmpty {
			
			return subtitle
		}
		
		return $0.title
		 
	})))
	private lazy var moreButton:LY_Button = {
		
		$0.image = UIImage(systemName: "plus.circle.fill")
		$0.style = .transparent
		$0.showsMenuAsPrimaryAction = true
		$0.setContentHuggingPriority(.defaultHigh, for: .horizontal)
		$0.configuration?.contentInsets = .zero
		$0.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-4)
		return $0
		
	}(LY_Button())
	private var changeValueTimer: Timer?
	public var value:Double = 0.0 {
		
		didSet {
			
			update()
		}
	}
	public var minValue: Double = 0.0
	public var maxValue: Double = Double.greatestFiniteMagnitude
	public var step: Double = 1.0
	private var buttonsSize:CGFloat = 2*UI.Margins
	private lazy var decreaseButton: LY_Button = {
		
		$0.image = UIImage(systemName: "minus")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.titleFont = Fonts.Content.Text.Bold
		$0.addAction(.init(handler: { [weak self] _ in
			
			self?.decrease()
			
		}), for: .touchUpInside)
		$0.addAction(.init(handler: { [weak self] _ in
			
			self?.decrease()
			
		}), for: .touchUpOutside)
		$0.addAction(.init(handler: { [weak self] _ in
			
			self?.decrease()
			
		}), for: .touchCancel)
		$0.addAction(.init(handler: { [weak self] _ in
			
			self?.changeValueTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
				
				if self?.value != self?.minValue {
					
					self?.value -= self?.step ?? 0.0
					self?.consumable?.quantity = self?.value
					self?.update()
					self?.handler?(self?.consumable)
				}
			}
			
		}), for: .touchDown)
		$0.snp.makeConstraints { make in
			make.width.equalTo(buttonsSize)
		}
		$0.configuration?.background.cornerRadius = buttonsSize/2.5
		return $0
		
	}(LY_Button())
	private lazy var increaseButton: LY_Button = {
		
		$0.image = UIImage(systemName: "plus")?.applyingSymbolConfiguration(.init(scale: .small))
		$0.titleFont = Fonts.Content.Text.Bold
		$0.addAction(.init(handler: { [weak self] _ in
			
			self?.increase()
			
		}), for: .touchUpInside)
		$0.addAction(.init(handler: { [weak self] _ in
			
			self?.increase()
			
		}), for: .touchUpOutside)
		$0.addAction(.init(handler: { [weak self] _ in
			
			self?.increase()
			
		}), for: .touchCancel)
		$0.addAction(.init(handler: { [weak self] _ in
			
			self?.changeValueTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
				
				if self?.value != self?.maxValue {
					
					self?.value += self?.step ?? 0.0
					self?.consumable?.quantity = self?.value
					self?.update()
					self?.handler?(self?.consumable)
				}
			}
			
		}), for: .touchDown)
		$0.snp.makeConstraints { make in
			make.width.equalTo(buttonsSize)
		}
		$0.configuration?.background.cornerRadius = buttonsSize/2.5
		return $0
		
	}(LY_Button())
	private lazy var textField:LY_TextField = {
		
		$0.isFloatingPlaceholder = false
		$0.clearButtonMode = .never
		$0.placeholder = String(key: "consumable.quantity.stepper.placeholder")
		$0.placeholderFont = Fonts.Content.Text.Regular.withSize(Fonts.Size-3)
		$0.keyboardType = .decimalPad
		$0.font = Fonts.Content.Text.Regular.withSize(Fonts.Size-2)
		$0.returnHandler = { _ in
			
			UIApplication.hideKeyboard()
		}
		$0.beginHandler = { textField in
			
			textField?.text = textField?.text?.filter { char in
				char.isWholeNumber || char == "."
			}
		}
		$0.endHandler = { [weak self] textField in
			
			if let text = textField?.text, !text.isEmpty, let value = Double(text) {
				
				self?.value = value
				self?.consumable?.quantity = self?.value
				self?.update()
				self?.handler?(self?.consumable)
			}
			else {
				
				self?.update()
			}
		}
		$0.snp.makeConstraints { make in
			make.width.equalTo(5*UI.Margins)
		}
		
		let stackView:UIStackView = .init(frame: CGRect(x: 0, y: 0, width: 10, height: 4.5*UI.Margins))
		stackView.backgroundColor = Colors.Background.View
		stackView.axis = .horizontal
		stackView.alignment = .fill
		stackView.isLayoutMarginsRelativeArrangement = true
		stackView.layoutMargins = .init(UI.Margins)
		stackView.addLine(position: .top)
		stackView.addArrangedSubview(segmentedControl)
		stackView.addArrangedSubview(moreButton)
		
		let button:LY_Button = .init(String(key: "consumable.quantity.stepper.button")) { [weak self] _ in
			
			self?.textField.resignFirstResponder()
		}
		button.isPrimary = false
		button.setContentHuggingPriority(.defaultHigh, for: .horizontal)
		button.configuration?.contentInsets = .init(UI.Margins/5)
		button.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-4)
		stackView.addArrangedSubview(button)
		
		$0.inputAccessoryView = stackView
		
		return $0
		
	}(LY_TextField())
	
	deinit {
		
		invalidateTimer()
	}
	
	override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		backgroundColor = .clear
		
		let stackView: UIStackView = .init(arrangedSubviews: [decreaseButton,textField,increaseButton])
		stackView.axis = .horizontal
		stackView.alignment = .fill
		stackView.spacing = UI.Margins/2
		addSubview(stackView)
		stackView.snp.makeConstraints { make in
			make.edges.equalToSuperview().inset(UI.Margins/4)
			make.height.equalTo(buttonsSize)
		}
	}
	
	required init?(coder: NSCoder) {
		
		super.init(coder: coder)
	}
	
	private func decrease() {
		
		invalidateTimer()
		
		if value != minValue {
			
			value -= step
			consumable?.quantity = value
			update()
			handler?(consumable)
		}
	}
	
	private func increase() {
		
		invalidateTimer()
		
		if value != maxValue {
			
			value += step
			consumable?.quantity = value
			update()
			handler?(consumable)
		}
	}
	
	private func invalidateTimer() {
		
		changeValueTimer?.invalidate()
		changeValueTimer = nil
	}
	
	private func update() {
		
		decreaseButton.isEnabled = value != minValue
		decreaseButton.style = decreaseButton.isEnabled ? .solid : .tinted
		decreaseButton.configuration?.background.cornerRadius = buttonsSize/2.5
		
		increaseButton.isEnabled = value != maxValue
		increaseButton.style = increaseButton.isEnabled ? .solid : .tinted
		increaseButton.configuration?.background.cornerRadius = buttonsSize/2.5
		
		textField.text = value != minValue ? consumable?.readableQuantity : nil
	}
	
	private func updateSegmentedControl() {
		
		let index = units.firstIndex(where: { $0.subtitle?.lowercased() == consumable?.unit?.subtitle?.lowercased() }) ?? LY_SegmentedControl.noSegment
		segmentedControl.selectedSegmentIndex = index >= 0 && index<segmentedControl.numberOfSegments ? index : LY_SegmentedControl.noSegment
	}
	
	private func updateMoreMenu() {
		
		moreButton.menu = .init(title: String(key: "consumable.quantity.stepper.units"), children: units.compactMap({ unit in
			
			if let title = unit.title {
				
				return UIAction(title: title, subtitle: unit.subtitle, image: consumable?.unit == unit ? UIImage(systemName: "checkmark.circle.fill")?.applyingSymbolConfiguration(.init(paletteColors: [Colors.Primary])) : nil, handler: { [weak self] _ in
					
					self?.consumable?.unit = unit
					
					self?.updateSegmentedControl()
					self?.updateMoreMenu()
				})
			}
			
			return nil
			
		}))
	}
}
