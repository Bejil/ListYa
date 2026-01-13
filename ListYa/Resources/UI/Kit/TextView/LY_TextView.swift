//
//  LY_TextView.swift
//  ListYa
//
//  Created by BLIN Michael on 26/01/2023.
//

import Foundation
import UIKit

public class LY_TextView: UITextView {
	
	public var didBeginEditing:((LY_TextView?)->Void)?
	public var didChangeEditing:((LY_TextView?)->Void)?
	public var didEndEditing:((LY_TextView?)->Void)?
	public var didSelect:((LY_TextView?)->Void)?
	public var didReturn:((LY_TextView?)->Void)?
	public override var text: String! {
		
		didSet {
			
			updateCount()
		}
	}
	public var isValid:Bool {
		
		set {
			
			updateBorder()
		}
		
		get {
			
			if isMandatory {
				
				if text.isEmpty {
					
					return false
				}
				else if let min = min, text.count < min {
					
					return false
				}
				else if let max = max, text.count > max {
					
					return false
				}
			}
			
			return true
		}
	}
	public var isMandatory:Bool = false {
		
		didSet {
			
			updateTitle()
		}
	}
	private lazy var infosStackView:UIStackView = {
		
		$0.backgroundColor = Colors.Background.View
		$0.axis = .horizontal
		$0.alignment = .top
		$0.spacing = UI.Margins/2
		$0.isLayoutMarginsRelativeArrangement = true
		$0.layoutMargins = .init(horizontal: UI.Margins, vertical: UI.Margins/2)
		$0.addLine(position: .bottom)
		return $0
		
	}(UIStackView(arrangedSubviews: [titleLabel,.init(),minLabel,countView,maxLabel]))
	public var title:String? {
		
		didSet {
			
			updateTitle()
		}
	}
	private lazy var titleLabel:LY_Label = {
		
		$0.setContentHuggingPriority(.init(1000), for: .horizontal)
		$0.setContentCompressionResistancePriority(.init(1000), for: .horizontal)
		$0.font = Fonts.Content.Text.Bold
		return $0
		
	}(LY_Label())
	public var min:Int? {
		
		didSet {
			
			updateCount()
			
			if let min = min?.formatted {
				
				minLabel.text = String(key: "textView.min") + " \(min)"
			}
		}
	}
	private lazy var minLabel:LY_Label = {
		
		$0.setContentHuggingPriority(.init(1), for: .horizontal)
		$0.setContentCompressionResistancePriority(.init(1), for: .horizontal)
		$0.font = Fonts.Content.Text.Regular.withSize(Fonts.Size-5)
		return $0
		
	}(LY_Label())
	private lazy var countView:UIView = {
		
		$0.setContentHuggingPriority(.init(1), for: .horizontal)
		$0.setContentCompressionResistancePriority(.init(1), for: .horizontal)
		$0.backgroundColor = tintColor
		$0.layer.cornerRadius = UI.CornerRadius
		$0.addSubview(countLabel)
		
		$0.snp.makeConstraints { make in
			make.height.equalTo(2*UI.CornerRadius)
		}
		
		countLabel.snp.makeConstraints { make in
			make.top.bottom.equalToSuperview()
			make.left.right.equalToSuperview().inset(UI.Margins/3)
		}
		
		return $0
		
	}(UIView())
	private lazy var countLabel:LY_Label = {
		
		$0.setContentHuggingPriority(.init(1), for: .horizontal)
		$0.setContentCompressionResistancePriority(.init(1), for: .horizontal)
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-5)
		$0.textColor = .white
		return $0
		
	}(LY_Label())
	public var max:Int? {
		
		didSet {
			
			updateCount()
			
			if let max = max?.formatted {
				
				maxLabel.text = String(key: "textView.max") + " \(max)"
			}
		}
	}
	private lazy var maxLabel:LY_Label = {
		
		$0.setContentHuggingPriority(.init(1), for: .horizontal)
		$0.setContentCompressionResistancePriority(.init(1), for: .horizontal)
		$0.font = Fonts.Content.Text.Regular.withSize(Fonts.Size-5)
		return $0
		
	}(LY_Label())
	public override var tintColor: UIColor! {
		
		didSet {
			
			countView.backgroundColor = tintColor
			updateBorder()
		}
	}
	
	convenience init() {
		
		self.init(frame: .zero)
		
		delegate = self
		tintColor = Colors.Primary
		font = Fonts.Content.Text.Regular
		backgroundColor = .white
		textColor = .black
		returnKeyType = .default
		autocapitalizationType = .sentences
		autocorrectionType = .default
		layer.borderWidth = 1.0
		layer.cornerRadius = UI.CornerRadius
		addSubview(infosStackView)
		
		snp.makeConstraints { make in
			make.height.greaterThanOrEqualTo(15*UI.Margins)
		}
		
		infosStackView.snp.makeConstraints { make in
			
			make.width.equalToSuperview()
			make.top.equalToSuperview()
			make.left.equalToSuperview()
		}
		
		updateCount()
		inputAccessoryView = nil
	}
	
	public override func layoutSubviews() {
		
		super.layoutSubviews()
		
		textContainerInset = .init(top: (infosStackView.isHidden ? 0 : infosStackView.frame.size.height) + ((3*UI.Margins)/4), left: UI.Margins/2, bottom: (3*UI.Margins)/4, right: UI.Margins/2)
		scrollIndicatorInsets = textContainerInset
	}
	
	public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
		
		super.traitCollectionDidChange(previousTraitCollection)
		
		updateBorder()
	}
	
	private func updateBorder() {
		
		layer.borderColor = isFirstResponder ? tintColor.cgColor : Colors.Content.Text.withAlphaComponent(0.1).cgColor
	}
	
	private func updateInfosView() {
		
		infosStackView.isHidden = (title?.isEmpty ?? true) && !isMandatory && min ?? 0 == 0 && max ?? 0 == 0
		layoutSubviews()
	}
	
	private func updateTitle() {
		
		updateInfosView()
		
		let titleAttributes: [NSAttributedString.Key: Any] = [.font: Fonts.Content.Text.Bold as Any, .foregroundColor: Colors.Content.Text as Any]
		let titleAttributedString:NSMutableAttributedString = .init(string: title ?? "", attributes: titleAttributes)
		
		if isMandatory {
			
			let mandatoryAttributes: [NSAttributedString.Key: Any] = [.font: Fonts.Content.Text.Bold as Any, .foregroundColor: Colors.Button.Delete.Background as Any]
			titleAttributedString.append(.init(string: " ﹡", attributes: mandatoryAttributes))
		}
		
		titleLabel.attributedText = titleAttributedString
	}
	
	private func updateCount() {
		
		updateInfosView()
		
		countLabel.text = text.count.formatted
		minLabel.isHidden = min == nil
		maxLabel.isHidden = max == nil
		countView.isHidden = minLabel.isHidden && maxLabel.isHidden
	}
}

extension LY_TextView : UITextViewDelegate {
	
	public func textViewDidBeginEditing(_ textView: UITextView) {
		
		didBeginEditing?(self)
		
		snp.remakeConstraints { make in
			
			make.height.equalTo(CGFloat.maximum(15*UI.Margins, contentSize.height))
		}
	}
	
	public func textViewDidEndEditing(_ textView: UITextView) {
		
		didEndEditing?(self)
	}
	
	public func textViewDidChange(_ textView: UITextView) {
		
		updateCount()
		
		didChangeEditing?(self)
		
		snp.remakeConstraints { make in
			
			make.height.equalTo(CGFloat.maximum(15*UI.Margins, contentSize.height))
		}
	}
	
	public func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
		
		if let max = max, max != 0 {
			
			return self.text.count + (text.count - range.length) <= max
		}
		
		if text == "\n" {
			
			didReturn?(self)
		}
		
		return true
	}
	
	public func textViewDidChangeSelection(_ textView: UITextView) {
		
		didSelect?(self)
	}
	
	public func scrollViewDidScroll(_ scrollView: UIScrollView) {
		
		infosStackView.snp.updateConstraints { make in
			
			make.top.equalToSuperview().inset(scrollView.contentOffset.y > 0 ? scrollView.contentOffset.y : 0)
		}
	}
}
