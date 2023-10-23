//
//  LY_Lists_Detail_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 11/05/2023.
//

import Foundation
import UIKit

public class LY_Lists_Detail_ViewController : LY_ViewController {
	
	public var list:LY_List? {
		
		didSet {
			
			navigationItem.title = list?.fullName
			navigationItem.rightBarButtonItem = exportBarButtonItem
			
			let state = !(list?.consumables.isEmpty ?? true)
			placeholderView.isHidden = state
			stackView.isHidden = !state
			
			tableView.reloadData()
			
			if let description = list?.description {
				
				descriptionLabel.attributedText = description.rtfAttributedString
				descriptionLabel.textColor = Colors.Content.Text
			}
			else {
				
				descriptionLabel.text = String(key: "inspirations.description.placeholder")
				descriptionLabel.textColor = Colors.Content.Text.withAlphaComponent(0.5)
			}
			
			if let pictureUrl = list?.pictureUrl, descriptionImageView.url == nil {
				
				descriptionImageView.url = pictureUrl
				descriptionImageView.contentMode = .scaleAspectFill
			}
		}
	}
	private lazy var exportBarButtonItem:UIBarButtonItem = {
		
		let button:LY_Button = .init() { [weak self] button in
			
			self?.export()
		}
		button.style = .transparent
		button.snp.removeConstraints()
		button.showTouchEffect = false
		button.image = UIImage(systemName: "arrow.down.square")?.applyingSymbolConfiguration(.init(scale: .small))
		button.configuration?.contentInsets = .init(horizontal: UI.Margins/2, vertical: UI.Margins/3)
		$0.customView = button
		return $0
		
	}(UIBarButtonItem())
	public lazy var tableView:LY_TableView = {
		
		$0.register(LY_List_Consumable_TableViewCell.self, forCellReuseIdentifier: LY_List_Consumable_TableViewCell.identifier)
		$0.delegate = self
		$0.dataSource = self
		return $0
		
	}(LY_TableView())
	public lazy var descriptionLabel:LY_Label = {
		
		$0.numberOfLines = 3
		$0.font = Fonts.Content.Text.Regular.withSize(Fonts.Size-1)
		return $0
		
	}(LY_Label())
	private lazy var descriptionImageView:LY_ImageView = {
		
		$0.contentMode = .scaleAspectFit
		$0.tintColor = Colors.Content.Text.withAlphaComponent(0.5)
		$0.layer.cornerRadius = (2.5*UI.Margins)/2.5
		$0.layer.masksToBounds = true
		$0.snp.makeConstraints { make in
			make.width.equalTo(5*UI.Margins)
			make.height.equalTo(3*UI.Margins)
		}
		return $0
		
	}(LY_ImageView(image: UIImage(systemName: "text.below.photo.fill")))
	public lazy var descriptionView:UIView = {
		
		let stackView:UIStackView = .init(arrangedSubviews: [descriptionLabel,descriptionImageView])
		stackView.addLine(position: .top)
		stackView.axis = .horizontal
		stackView.alignment = .center
		stackView.spacing = UI.Margins
		stackView.isLayoutMarginsRelativeArrangement = true
		stackView.layoutMargins.top = UI.Margins
		$0.addSubview(stackView)
		stackView.snp.makeConstraints { make in
			make.top.equalToSuperview()
			make.right.bottom.left.equalToSuperview().inset(UI.Margins)
		}
		
		return $0
		
	}(UIView())
	public lazy var stackView:UIStackView = {
		
		$0.axis = .vertical
		$0.spacing = UI.Margins
		return $0
		
	}(UIStackView(arrangedSubviews: [tableView,descriptionView,buttonsStackView]))
	public lazy var buttonsStackView:UIStackView = {
		
		$0.axis = .horizontal
		$0.alignment = .center
		$0.distribution = .fillEqually
		$0.spacing = UI.Margins
		$0.isLayoutMarginsRelativeArrangement = true
		$0.layoutMargins = .init(horizontal: UI.Margins)
		return $0
		
	}(UIStackView())
	
	public override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
		
		super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
		
		hidesBottomBarWhenPushed = true
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func loadView() {
		
		super.loadView()
		
		view.insertSubview(stackView, at: 0)
		stackView.snp.makeConstraints { make in
			make.edges.equalTo(view.safeAreaLayoutGuide)
		}
	}
	
	public func export() {
		
		let fullName = list?.fullName
		let consumables = list?.consumables.compactMap({ $0.fullName }).map({ "• \($0)" }) ?? []
		let strings = ([fullName] + consumables).compactMap({ $0 }).joined(separator: "\n")
		
		UI.MainController.present(UIActivityViewController(activityItems: [strings], applicationActivities: nil), animated: true, completion: nil)
	}
}

extension LY_Lists_Detail_ViewController : UITableViewDelegate, UITableViewDataSource {
	
	public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		
		return list?.consumables.count ?? 0
	}
	
	public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		let cell = tableView.dequeueReusableCell(withIdentifier: LY_List_Consumable_TableViewCell.identifier, for: indexPath) as! LY_List_Consumable_TableViewCell
		cell.consumable = list?.consumables[indexPath.row]
		return cell
	}
}

