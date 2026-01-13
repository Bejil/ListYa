//
//  LY_TagsView.swift
//  ChooseYourBoss
//
//  Created by BLIN Michael on 04/07/2023.
//

import Foundation
import UIKit

public class LY_TagsView : UIView {
	
	public class Item : Equatable {
		
		public static func == (lhs: LY_TagsView.Item, rhs: LY_TagsView.Item) -> Bool {
			
			return lhs.id == rhs.id
		}
		
		public var id:UUID = .init()
		
		public var contentInsets:UIEdgeInsets? = .init(UI.Margins/2)
		public var padding:CGFloat? = 3*UI.Margins/4
		
		public var cornerRadius:CGFloat? = UI.Margins/2
		
		public var backgroundColor: UIColor? = Colors.Secondary
		public var selectedBackgroundColor: UIColor? = Colors.Secondary
		
		public var borderColor: UIColor?
		public var selectedBorderColor: UIColor?
		
		public var leftView:UIView?
		
		public var title: String?
		public var titleFont: UIFont? = Fonts.Content.Text.Bold.withSize(Fonts.Size-3)
		public var titleTextColor: UIColor? = .white
		public var titleSelectedTextColor: UIColor? = .white
		
		public var subtitle: String?
		public var subtitleFont: UIFont? = Fonts.Content.Text.Regular.withSize(Fonts.Size-4)
		public var subtitleTextColor: UIColor? = .white.withAlphaComponent(0.75)
		public var subtitleSelectedTextColor: UIColor? = .white.withAlphaComponent(0.75)
		
		public var rightView:UIView?
		
		public var menu:UIMenu?
		public var customData:Any?
		public var handler:((LY_TagsView?,Item?,Bool?)->Void)?
	}
	
	private class Layout: UICollectionViewFlowLayout {
		
		private class Row {
			
			var attributes = [UICollectionViewLayoutAttributes]()
			var spacing: CGFloat = 0
			var rowWidth: CGFloat {
				
				return attributes.reduce(0, { result, attribute -> CGFloat in
					
					return result + attribute.frame.width
				}) + CGFloat(attributes.count - 1) * spacing
			}
			
			init(spacing: CGFloat) {
				
				self.spacing = spacing
			}
			
			func add(attribute: UICollectionViewLayoutAttributes) {
				
				attributes.append(attribute)
			}
			
			func centerLayout(collectionViewWidth: CGFloat) {
				
				let padding = (collectionViewWidth - rowWidth) / 2
				var offset = padding
				
				for attribute in attributes {
					
					attribute.frame.origin.x = offset
					offset += attribute.frame.width + spacing
				}
			}
		}
		
		public var isCentered:Bool = false
		
		override init() {
			
			super.init()
			
			sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
			minimumLineSpacing = UI.Margins/2
			minimumInteritemSpacing = UI.Margins/2
			scrollDirection = .vertical
			estimatedItemSize = UICollectionViewFlowLayout.automaticSize
		}
		
		required init?(coder: NSCoder) {
			
			fatalError("init(coder:) has not been implemented")
		}
		
		public override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
			
			if isCentered {
				
				guard let attributes = super.layoutAttributesForElements(in: rect) else {
					
					return nil
				}
				
				var rows = [Row]()
				var currentRowY: CGFloat = -1
				
				for attribute in attributes {
					
					if currentRowY != attribute.frame.midY {
						
						currentRowY = attribute.frame.midY
						rows.append(Row(spacing: 10))
					}
					
					rows.last?.add(attribute: attribute)
				}
				
				rows.forEach { $0.centerLayout(collectionViewWidth: collectionView?.frame.width ?? 0) }
				
				return rows.flatMap { $0.attributes }
			}
			else{
				
				var newAttributesArray = [UICollectionViewLayoutAttributes]()
				let superAttributesArray = super.layoutAttributesForElements(in: rect)!
				
				for (index, attributes) in superAttributesArray.enumerated() {
					
					if index == 0 || superAttributesArray[index - 1].frame.origin.y != attributes.frame.origin.y {
						
						attributes.frame.origin.x = sectionInset.left
					}
					else {
						
						let previousAttributes = superAttributesArray[index - 1]
						let previousFrameRight = previousAttributes.frame.origin.x + previousAttributes.frame.width
						attributes.frame.origin.x = previousFrameRight + minimumInteritemSpacing
					}
					
					newAttributesArray.append(attributes)
				}
				
				return newAttributesArray
			}
		}
	}
	
	private class Cell: LY_CollectionViewCell {
		
		public override class var identifier: String {
			
			return "tagsViewCollectionViewCellIdentifier"
		}
		public var item:Item? {
			
			didSet {
				
				contentStackView.layoutMargins = item?.contentInsets ?? .zero
				contentStackView.spacing = item?.padding ?? 3*UI.Margins/4
				
				contentView.layer.cornerRadius = item?.cornerRadius ?? 0.0
				
				contentView.backgroundColor = item?.backgroundColor
				contentView.layer.borderColor = item?.backgroundColor?.cgColor
				
				leftView.isHidden = item?.leftView == nil
				if let itemLeftView = item?.leftView {
					
					leftView.addSubview(itemLeftView)
					itemLeftView.snp.makeConstraints { make in
						make.edges.equalToSuperview()
					}
				}
				else {
					
					leftView.subviews.forEach({ $0.removeFromSuperview() })
				}
				
				titleLabel.isHidden = item?.title == nil
				titleLabel.text = item?.title
				titleLabel.font = item?.titleFont
				titleLabel.textColor = item?.titleTextColor
				
				subtitleLabel.isHidden = item?.subtitle == nil
				subtitleLabel.text = item?.subtitle
				subtitleLabel.font = item?.subtitleFont
				subtitleLabel.textColor = item?.subtitleTextColor
				
				textStackView.isHidden = textStackView.arrangedSubviews.allSatisfy({ $0.isHidden })
				
				rightView.isHidden = item?.rightView == nil
				if let itemRightView = item?.rightView {
					
					rightView.addSubview(itemRightView)
					itemRightView.snp.makeConstraints { make in
						make.edges.equalToSuperview()
					}
				}
				else {
					
					rightView.subviews.forEach({ $0.removeFromSuperview() })
				}
				
				menuButton.isHidden = item?.menu == nil
				menuButton.menu = item?.menu
				
				if menuButton.isHidden {
					
					menuButton.snp.removeConstraints()
				}
				else {
					
					menuButton.snp.makeConstraints { make in
						make.edges.equalToSuperview()
					}
				}
			}
		}
		private lazy var leftView:UIView = .init()
		private lazy var titleLabel:LY_Label = .init()
		private lazy var subtitleLabel:LY_Label = .init()
		private lazy var rightView:UIView = .init()
		private lazy var menuButton:UIButton = {
			
			$0.showsMenuAsPrimaryAction = true
			return $0
			
		}(UIButton())
		private lazy var textStackView:UIStackView = {
			
			$0.axis = .vertical
			return $0
			
		}(UIStackView(arrangedSubviews: [titleLabel,subtitleLabel]))
		private lazy var contentStackView:UIStackView = {
			
			$0.axis = .horizontal
			$0.alignment = .center
			$0.isLayoutMarginsRelativeArrangement = true
			return $0
			
		}(UIStackView(arrangedSubviews: [leftView,textStackView,rightView]))
		public var maxWidth: CGFloat? = nil {
			
			didSet {
				
				if let maxWidth = maxWidth {
					
					contentView.snp.updateConstraints { (make) in
						make.width.lessThanOrEqualTo(maxWidth)
					}
				}
			}
		}
		
		public override init(frame: CGRect) {
			
			super.init(frame: frame)
			
			contentView.addSubview(contentStackView)
			contentStackView.snp.makeConstraints { make in
				make.edges.equalToSuperview()
			}
			
			contentView.addSubview(menuButton)
		}
		
		required init?(coder: NSCoder) {
			
			fatalError("init(coder:) has not been implemented")
		}
		
		public override func prepareForReuse() {
			
			super.prepareForReuse()
			
			item = nil
		}
		
		override var isSelected: Bool {
			
			didSet {
				
				contentView.backgroundColor = !isSelected ? item?.backgroundColor : item?.selectedBackgroundColor
				contentView.layer.borderColor = (!isSelected ? item?.backgroundColor : item?.selectedBorderColor)?.cgColor
				
				titleLabel.textColor = !isSelected ? item?.titleTextColor : item?.titleSelectedTextColor
				subtitleLabel.textColor = !isSelected ? item?.subtitleTextColor : item?.subtitleSelectedTextColor
			}
		}
	}
	
	public var items:[Item] = .init() {
		
		didSet {
			
			collectionView.reloadData()
		}
	}
	public var isEmpty:Bool {
		
		return items.isEmpty
	}
	public var isCentered:Bool = false {
		
		didSet {
			
			collectionViewLayout.isCentered = isCentered
			collectionView.reloadData()
		}
	}
	private lazy var collectionViewLayout:Layout = {
		
		$0.isCentered = false
		return $0
		
	}(Layout())
	private lazy var collectionView:UICollectionView = {
		
		$0.backgroundColor = .clear
		$0.isScrollEnabled = false
		$0.allowsMultipleSelection = true
		$0.register(Cell.self, forCellWithReuseIdentifier: Cell.identifier)
		$0.delegate = self
		$0.dataSource = self
		return $0
		
	}(UICollectionView(frame: .zero, collectionViewLayout: collectionViewLayout))
	private var collectionViewContentSizeObserver:NSKeyValueObservation?
	
	deinit {
		
		collectionViewContentSizeObserver?.invalidate()
		collectionViewContentSizeObserver = nil
	}
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		addSubview(collectionView)
		collectionView.snp.makeConstraints { (make) in
			make.edges.equalToSuperview()
			make.height.equalTo(0)
		}
		
		collectionViewContentSizeObserver = collectionView.observe(\.contentSize) { view, _ in
			
			view.snp.updateConstraints({ make in
				
				make.height.equalTo(view.contentSize.height)
			})
		}
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public func reset() {
		
		items.removeAll()
	}
	
	public func add(_ item:Item) {
		
		items.append(item)
	}
	
	public func add(_ string:String) {
		
		let item:LY_TagsView.Item = .init()
		item.title = string
		add(item)
	}
	
	public func delete(_ item:Item?) {
		
		items.removeAll(where: { $0 == item })
	}
}

extension LY_TagsView : UICollectionViewDelegate, UICollectionViewDataSource {
	
	public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
		
		return items.count
	}
	
	public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
		
		let cell:Cell = collectionView.dequeueReusableCell(withReuseIdentifier: Cell.identifier, for: indexPath) as! Cell
		cell.item = items[indexPath.row]
		cell.maxWidth = collectionView.frame.size.width
		return cell
	}
	
	public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
		
		let state = true
		collectionView.cellForItem(at: indexPath)?.isSelected = state
		items[indexPath.row].handler?(self,items[indexPath.row],state)
	}
	
	public func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
		
		let state = false
		collectionView.cellForItem(at: indexPath)?.isSelected = state
		items[indexPath.row].handler?(self,items[indexPath.row],state)
	}
}
