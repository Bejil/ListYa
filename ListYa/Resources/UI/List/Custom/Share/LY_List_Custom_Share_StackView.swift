//
//  LY_List_Custom_Share_StackView.swift
//  ListYa
//
//  Created by BLIN Michael on 23/05/2023.
//

import Foundation
import UIKit
import Alamofire
import AlamofireImage

public class LY_List_Custom_Share_StackView : UIStackView {
	
	private var size:CGFloat = 1.5*UI.Margins
	public var list:LY_List? {
		
		didSet {
			
			var lc_users:[(LY_User,Bool)] = .init()
			
			let taskGroup = DispatchGroup()
			
			list?.shares?.compactMap({ $0 }).prefix(3).forEach({ share in
				
				taskGroup.enter()
				
				LY_User.get(share.uid) { user, _ in
					
					if let user = user, let isSynch = share.isSynch {
						
						lc_users.append((user,isSynch))
					}
					
					taskGroup.leave()
				}
			})
			
			taskGroup.notify(queue: .main) { [weak self] in
			
				self?.users = lc_users
			}
		}
	}
	private var users:[(LY_User,Bool)]? {
		
		didSet {
			
			arrangedSubviews.forEach({
				
				$0.removeFromSuperview()
			})
			
			users?.prefix(3).forEach({
				
				let imageView:UIImageView = getImageView()
				addArrangedSubview(imageView)
				
				if let pictureUrl = $0.0.pictureUrl {
					
					imageView.showLoadingIndicatorView()
					
					AF.request(pictureUrl).responseImage { response in
						
						imageView.dismissLoadingIndicatorView()
						
						if let image = response.value {
							
							imageView.image = image
						}
					}
				}
			})
			
			tableView.reloadData()
		}
	}
	private lazy var moreLabel:LY_Label = {
		
		$0.backgroundColor = .lightGray
		$0.textColor = Colors.Content.Text
		$0.font = Fonts.Content.Text.Bold.withSize(Fonts.Size-4)
		$0.textAlignment = .center
		setUp($0)
		return $0
		
	}(LY_Label())
	private lazy var tableView:LY_TableView = {
		
		$0.allowsSelection = false
		$0.register(LY_List_Custom_Share_TableViewCell.self, forCellReuseIdentifier: LY_List_Custom_Share_TableViewCell.identifier)
		$0.isEditing = true
		$0.isHeightDynamic = true
		$0.delegate = self
		$0.dataSource = self
		return $0
		
	}(LY_TableView())
	private lazy var alertController:LY_Alert_Controller = {
		
		$0.title = String(key: "list.share.list.alert.title")
		$0.add(UIImage(named: "placeholder_share"))
		$0.add(String(key: "list.share.list.alert.content"))
		$0.add(tableView)
		$0.addDismissButton()
		return $0
		
	}(LY_Alert_Controller())
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		axis = .horizontal
		alignment = .fill
		spacing = -size/3
		
		addGestureRecognizer(UITapGestureRecognizer(block: { [weak self] _ in
			
			self?.alertController.present(as: .Sheet)
		}))
	}
	
	required init(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	private func getImageView() -> UIImageView {
		
		let imageView:UIImageView = .init(image: UIImage(named: "placeholder_profile"))
		imageView.contentMode = .scaleAspectFill
		setUp(imageView)
		return imageView
	}
	
	private func setUp(_ view:UIView) {
		
		view.clipsToBounds = true
		view.snp.makeConstraints { make in
			make.size.equalTo(size)
		}
		view.layer.cornerRadius = (size)/2.5
		view.layer.masksToBounds = true
		view.layer.borderColor = UIColor.white.cgColor
		view.layer.borderWidth = 1.0
	}
}

extension LY_List_Custom_Share_StackView : UITableViewDelegate, UITableViewDataSource {
	
	public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		
		return users?.count ?? 0
	}
	
	public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		let cell = tableView.dequeueReusableCell(withIdentifier: LY_List_Custom_Share_TableViewCell.identifier, for: indexPath) as! LY_List_Custom_Share_TableViewCell
		cell.user = users?[indexPath.row].0
		cell.isSynch = users?[indexPath.row].1
		return cell
	}
	
	public func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
		
		let cell = tableView.cellForRow(at: indexPath)
		cell?.showLoadingIndicatorView()
		
		let sharedList = list?.shares?.first(where: { $0.uid == users?[indexPath.row].0.uid })
		
		LY_List.deleteCustom(sharedList?.id) { [weak self] error in
			
			cell?.dismissLoadingIndicatorView()
			
			if let error = error {
				
				LY_Alert_Controller.present(error)
			}
			else {
				
				self?.list?.shares?.removeAll(where: { $0.uid == self?.users?[indexPath.row].0.uid })
				self?.list?.sharedUids?.removeAll(where: { $0 == self?.users?[indexPath.row].0.uid })
				
				cell?.showLoadingIndicatorView()
				
				self?.list?.updateCustom() { [weak self] error in
					
					cell?.dismissLoadingIndicatorView()
					
					if let error = error {
						
						LY_Alert_Controller.present(error)
					}
					else {
						
						self?.users?.remove(at: indexPath.row)
						
						if self?.users?.isEmpty ?? true {
							
							tableView.reloadData()
							self?.alertController.close()
						}
						else {
							
							tableView.deleteRows(at: [indexPath], with: .left)
						}
					}
				}
			}
		}
	}
	
	public func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
		
		return .delete
	}
	
	public func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
		
		return true
	}
}
