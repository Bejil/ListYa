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
			
			let personsNumber = list?.persons ?? 0
			let personsString = personsNumber == 0 ? String(key: "list.persons.unknown") : "\(personsNumber)"
			
			personsStepper.value = Double(list?.persons ?? 0)
			personsStepper.isHidden = !(list?.isOwner ?? false || LY_User.current?.isAdmin ?? false) || list?.isLocked ?? false
			
			personsLabel.text = [personsString,personsStepper.isHidden ? "\n" : nil,String(key: "list.persons.label")].compactMap({ $0 }).joined(separator: " ")
			
			if personsStepper.isHidden {
				
				personsLabel.set(font:Fonts.Content.Title.H3, color: personsNumber == 0 ? Colors.Content.Text.withAlphaComponent(0.5) : Colors.Primary, string: personsString)
			}
		}
	}
	public lazy var tableView:LY_TableView = {
		
		$0.register(LY_List_Consumable_TableViewCell.self, forCellReuseIdentifier: LY_List_Consumable_TableViewCell.identifier)
		$0.delegate = self
		$0.dataSource = self
		$0.separatorInset = .zero
		return $0
		
	}(LY_TableView())
	public lazy var descriptionLabel:LY_Label = {
		
		$0.numberOfLines = 3
		$0.font = Fonts.Content.Text.Regular.withSize(Fonts.Size-1)
		return $0
		
	}(LY_Label())
	private lazy var descriptionImageView:LY_ImageView = {
		
		$0.contentMode = .center
		$0.tintColor = Colors.Content.Text.withAlphaComponent(0.5)
		$0.layer.cornerRadius = (2.5*UI.Margins)/2.5
		$0.layer.masksToBounds = true
		$0.snp.makeConstraints { make in
			make.size.equalTo(3*UI.Margins)
		}
		return $0
		
	}(LY_ImageView(image: UIImage(systemName: "text.justify.left")?.applyingSymbolConfiguration(.init(scale: .medium))))
	private lazy var personsLabel:LY_Label = {
		
		$0.setContentCompressionResistancePriority(.init(1000), for: .vertical)
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-3)
		$0.textAlignment = .center
		return $0
		
	}(LY_Label())
	private lazy var personsStepper:LY_Stepper = {
		
		$0.setContentHuggingPriority(.init(1000), for: .horizontal)
		$0.transform = .init(scaleX: 0.9, y: 0.9)
		$0.addAction(.init(handler: { [weak self] _ in
			
			self?.personsStepper.showLoadingIndicatorView()
			
			self?.list?.persons = Int(self?.personsStepper.value ?? 0.0)
			self?.list?.updateCustom { error in
				
				self?.personsStepper.dismissLoadingIndicatorView()
				
				if let error = error {
					
					LY_Alert_Controller.present(error)
				}
			}
			
		}), for: .valueChanged)
		return $0
		
	}(LY_Stepper())
	public lazy var descriptionStackView:UIStackView = {
		
		$0.axis = .horizontal
		$0.alignment = .center
		$0.spacing = UI.Margins
		
		let personsStackView:UIStackView = .init(arrangedSubviews: [personsLabel,personsStepper])
		personsStackView.axis = .vertical
		personsStackView.spacing = UI.Margins/2
		$0.addArrangedSubview(personsStackView)
		
		return $0
		
	}(UIStackView(arrangedSubviews: [descriptionImageView,descriptionLabel]))
	public lazy var descriptionView:UIView = {
		
		$0.addLine(position: .top)
		$0.addSubview(descriptionStackView)
		descriptionStackView.snp.makeConstraints { make in
			make.edges.equalToSuperview().inset(UI.Margins)
		}
		
		return $0
		
	}(UIView())
	public lazy var stackView:UIStackView = {
		
		$0.axis = .vertical
		return $0
		
	}(UIStackView(arrangedSubviews: [tableView,descriptionView,buttonsStackView]))
	public lazy var buttonsStackView:UIStackView = {
		
		$0.addLine(position: .top)
		$0.axis = .horizontal
		$0.alignment = .center
		$0.distribution = .fillEqually
		$0.spacing = UI.Margins
		$0.isLayoutMarginsRelativeArrangement = true
		$0.layoutMargins = .init(horizontal: UI.Margins)
		$0.layoutMargins.top = UI.Margins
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

