//
//  LY_TableViewHeaderView.swift
//  ListYa
//
//  Created by BLIN Michael on 22/03/2023.
//

import Foundation
import UIKit

public class LY_TableViewHeaderView : UITableViewHeaderFooterView {
	
	public class var identifier: String {
		
		return "tableViewHeaderView"
	}
	public lazy var label:LY_Label = {
		
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-1)
		$0.textColor = Colors.Content.Text.withAlphaComponent(0.75)
		return $0
		
	}(LY_Label())
	private lazy var blurredEffectView:UIVisualEffectView = .init(effect: UIBlurEffect(style: traitCollection.userInterfaceStyle == .dark ? .dark : .extraLight))
	
	public override init(reuseIdentifier: String?) {
		
		super.init(reuseIdentifier: reuseIdentifier)
		
		contentView.addSubview(blurredEffectView)
		blurredEffectView.snp.makeConstraints { make in
			make.edges.equalToSuperview()
		}
		
		contentView.addSubview(label)
		label.snp.makeConstraints { make in
			make.left.right.equalToSuperview().inset(UI.Margins)
			make.top.bottom.equalToSuperview().inset(UI.Margins/2)
		}
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
		
		super.traitCollectionDidChange(previousTraitCollection)
		
		blurredEffectView.effect = UIBlurEffect(style: traitCollection.userInterfaceStyle == .dark ? .dark : .extraLight)
	}
}
