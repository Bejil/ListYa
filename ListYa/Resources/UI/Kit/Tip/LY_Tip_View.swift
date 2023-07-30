//
//  LY_Tip_View.swift
//  ListYa
//
//  Created by BLIN Michael on 16/05/2023.
//

import Foundation
import UIKit

public class LY_Tip_View : UIView {
	
	public var state:Bool {
		
		if let userDefaultKey = userDefaultKey {
			
			return UserDefaults.get(userDefaultKey) as? Bool ?? false
		}
		
		return false
	}
	public var userDefaultKey:UserDefaults.Keys? {
		
		return nil
	}
	public lazy var stackView:UIStackView = {
		
		$0.addArrangedSubview(imageView)
		$0.addArrangedSubview(contentStackView)
		$0.addArrangedSubview(closeButton)
		$0.axis = .horizontal
		$0.spacing = UI.Margins
		$0.alignment = .top
		$0.isLayoutMarginsRelativeArrangement = true
		$0.layoutMargins = .init(UI.Margins)
		$0.backgroundColor = Colors.Content.Text.withAlphaComponent(0.05)
		$0.layer.cornerRadius = UI.CornerRadius/2
		return $0
		
	}(UIStackView())
	public lazy var imageView:UIImageView = {
		
		$0.contentMode = .scaleAspectFit
		$0.snp.makeConstraints { make in
			make.size.equalTo(4.5*UI.Margins)
		}
		return $0
		
	}(UIImageView())
	public lazy var contentStackView:UIStackView = {
		
		$0.axis = .vertical
		$0.spacing = UI.Margins/2
		return $0
		
	}(UIStackView(arrangedSubviews: [titleLabel,contentLabel]))
	public lazy var titleLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Bold
		return $0
		
	}(LY_Label())
	public lazy var contentLabel:LY_Label = {
		
		$0.font = Fonts.Content.Text.Regular.withSize(Fonts.Size-2)
		$0.textColor = Colors.Content.Text.withAlphaComponent(0.85)
		return $0
		
	}(LY_Label())
	public lazy var closeButton:UIButton = {
		
		$0.setContentHuggingPriority(.init(1000), for: .horizontal)
		$0.setContentCompressionResistancePriority(.init(1000), for: .horizontal)
		return $0
		
	}(UIButton(type: .close, primaryAction: .init(handler: { [weak self] _ in
		
		if let key = self?.userDefaultKey {
			
			UserDefaults.set(true, key)
		}
		
		if let superview = self?.superview {
			
			self?.removeFromSuperview()
			
			if self?.state ?? false, let superview = superview as? LY_TableView, superview.tableHeaderView == self {
				
				superview.headerView = nil
			}
		}
	})))
	
	public override init(frame: CGRect) {
		
		super.init(frame: .zero)
		
		addSubview(stackView)
		stackView.snp.makeConstraints { make in
			make.edges.equalToSuperview().inset(UI.Margins)
		}
	}
	
	required init(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
}
