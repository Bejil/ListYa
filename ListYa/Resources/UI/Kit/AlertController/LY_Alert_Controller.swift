//
//  LY_Alert_Controller.swift
//  ListYa
//
//  Created by BLIN Michael on 08/06/2022.
//

import Foundation
import UIKit

public class LY_Alert_Controller : LY_ViewController {
	
	public enum Style {
		
		case Alert
		case Sheet
		case Popover
	}
	
	private var style:Style = .Alert
	public var dismissHandler:(()->Void)?
	public lazy var backgroundView:UIView = {
		
		$0.backgroundColor = Colors.Background.Dim
		$0.addGestureRecognizer(UITapGestureRecognizer(block: { [weak self] _ in
			
			self?.close()
		}))
		return $0
		
	}(UIView())
	private lazy var containerView:UIView = {
		
		$0.backgroundColor = Colors.Background.View
		$0.addSubview(dismissIndicatorView)
		dismissIndicatorView.snp.makeConstraints { make in
			make.top.right.left.equalToSuperview()
		}
		return $0
		
	}(UIView())
	public lazy var contentStackView:UIStackView = {
		
		$0.axis = .vertical
		$0.spacing = UI.Margins
		return $0
		
	}(UIStackView(arrangedSubviews: [titleLabel]))
	public lazy var titleLabel:LY_Label = {
		
		$0.font = Fonts.Content.Title.H1
		$0.textColor = Colors.Content.Title
		$0.textAlignment = .center
		return $0
		
	}(LY_Label())
	public override var title: String? {
		
		didSet {
			
			titleLabel.text = title
		}
	}
	private lazy var dismissIndicatorView:UIView = {
		
		let view:UIView = .init()
		view.backgroundColor = Colors.Background.Dim.withAlphaComponent(0.5)
		view.layer.cornerRadius = (UI.Margins/2)/2
		$0.addSubview(view)
		view.snp.makeConstraints { make in
			make.top.bottom.centerX.equalToSuperview().inset(UI.Margins/2)
			make.width.equalToSuperview().multipliedBy(1.0/3.0)
			make.height.equalTo(UI.Margins/2)
		}
		$0.addGestureRecognizer(UIPanGestureRecognizer(block: { [weak self] gestureRecognizer in
			
			if let strongSelf = self, let gestureRecognizer = gestureRecognizer as? UIPanGestureRecognizer {
				
				let velocity = gestureRecognizer.velocity(in: gestureRecognizer.view)
				
				if gestureRecognizer.state == .began {
					
					UIApplication.feedBack(.On)
				}
				else if gestureRecognizer.state == .changed {

					let translation  = gestureRecognizer.translation(in: strongSelf.view)

					if abs(velocity.y) > abs(velocity.x) {

						if translation.y >= 0 {

							strongSelf.containerView.snp.updateConstraints({ (make) in

								make.bottom.equalToSuperview().offset(translation.y)
							})
						}
					}
				}
				else if gestureRecognizer.state == .ended {

					let translation  = gestureRecognizer.translation(in: strongSelf.view)

					if velocity.y > 1300 || strongSelf.containerView.frame.size.height - translation.y < strongSelf.containerView.frame.size.height/2 {
						
						strongSelf.close()
					}
					else{
						
						UIApplication.feedBack(.On)
						
						UIView.animate {
							
							strongSelf.containerView.snp.updateConstraints({ (make) in
								
								make.bottom.equalToSuperview()
							})
							
							strongSelf.view.layoutIfNeeded()
						}
					}
				}
			}
		}))
		return $0
		
	}(UIView())
	public var popoverSourceView:UIView? = nil
	public var popoverSourceBarButtonItem:UIBarButtonItem? = nil
	
	public override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
		
		super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
		
		modalPresentationStyle = .overFullScreen
		
		view.backgroundColor = .clear
		
		view.addSubview(backgroundView)
		backgroundView.snp.makeConstraints { (make) in
			make.edges.equalToSuperview()
		}
		
		view.addSubview(containerView)
		
		let containerScrollView:UIScrollView = .init()
		containerScrollView.delegate = self
		containerView.addSubview(containerScrollView)
		containerScrollView.snp.makeConstraints { make in
			
			make.top.bottom.equalToSuperview().inset(2*UI.Margins)
			make.left.right.equalToSuperview().inset(UI.Margins)
		}
		
		containerScrollView.addSubview(contentStackView)
		
		contentStackView.snp.makeConstraints { (make) in
			
			make.top.bottom.equalToSuperview()
			make.leading.trailing.width.equalToSuperview().inset(UI.Margins)
			make.height.equalToSuperview().priority(700)
		}
		
		NotificationCenter.add(UIResponder.keyboardWillShowNotification) { [weak self] notification in
			
			if let keyboardHeight = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect)?.size.height {
				
				self?.keyboardDidMove(withHeight: Float(keyboardHeight - (self?.tabBarController?.tabBar.frame.size.height ?? 0.0)))
			}
		}
		
		NotificationCenter.add(UIResponder.keyboardWillHideNotification) { [weak self] _ in
			
			self?.keyboardDidMove(withHeight: 0.0)
		}
	}
	
	required public init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	private func keyboardDidMove(withHeight height: Float) {
		
		UIView.animate() {
			
			self.containerView.snp.remakeConstraints { make in
				
				if self.style == .Alert {
					
					make.height.lessThanOrEqualTo(self.view.safeAreaLayoutGuide).inset((4*Float(UI.Margins))+(height/2))
					make.centerX.equalTo(self.view.safeAreaLayoutGuide)
					make.centerY.equalTo(self.view.safeAreaLayoutGuide).offset(-height/2)
					make.width.equalTo(self.view.safeAreaLayoutGuide).multipliedBy(0.85)
				}
				else if self.style == .Sheet {
					
					make.height.lessThanOrEqualTo(self.view).inset((4*Float(UI.Margins))+(height/2))
					make.left.right.equalTo(self.view.safeAreaLayoutGuide)
					make.bottom.equalTo(self.view).inset(height)
				}
			}
			
			self.containerView.superview?.layoutIfNeeded()
		}
	}
	
	public func present(as style:Style = .Alert, _ completion:(()->Void)? = nil) {
		
		self.style = style
		
		backgroundView.alpha = 0.0
		
		if style == .Alert {
			
			containerView.layer.cornerRadius = UI.CornerRadius
			dismissIndicatorView.isHidden = true
			
			containerView.snp.makeConstraints { make in
				
				make.height.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(4*UI.Margins)
				make.center.equalTo(view.safeAreaLayoutGuide)
				make.width.equalTo(view.safeAreaLayoutGuide).multipliedBy(0.85)
			}
			
			containerView.transform = .init(translationX: 0, y: 3*UI.Margins)
			containerView.alpha = 0.0
			
			UI.MainController.present(self, animated: false) { [weak self] in
				
				UIView.animate() {
					
					self?.containerView.transform = .identity
					self?.containerView.alpha = 1.0
					self?.backgroundView.alpha = 0.75
					
				} _: {
					
					completion?()
				}
			}
		}
		else if style == .Sheet {
			
			containerView.layer.cornerRadius = UI.CornerRadius
			containerView.layer.maskedCorners = [.layerMinXMinYCorner,.layerMaxXMinYCorner]
			dismissIndicatorView.isHidden = false
			
			containerView.snp.makeConstraints { make in
				
				make.height.lessThanOrEqualTo(view.safeAreaLayoutGuide).inset(4*UI.Margins)
				make.left.right.equalTo(view)
				make.top.equalTo(view.snp.bottom)
			}
			
			UI.MainController.present(self, animated: false) {
				
				UIView.animate() {
					
					self.backgroundView.alpha = 0.5
					
					self.containerView.snp.remakeConstraints { make in
						
						make.height.lessThanOrEqualTo(self.view.safeAreaLayoutGuide).inset(4*UI.Margins)
						make.left.bottom.right.equalTo(self.view)
					}
					
					self.containerView.superview?.layoutIfNeeded()
				} _: {
					
					completion?()
				}
			}
		}
		else if style == .Popover {
			
			modalPresentationStyle = .popover
			popoverPresentationController?.delegate = self
			modalTransitionStyle = .crossDissolve
			popoverPresentationController?.backgroundColor = Colors.Background.View
			
			if let popoverSourceView = popoverSourceView {
				
				popoverPresentationController?.sourceView = UI.MainController.presentedViewController?.view ?? UI.MainController.view
				popoverPresentationController?.sourceRect = .zero
				
				if var lc_frame = popoverSourceView.superview?.convert(popoverSourceView.frame, to: UI.MainController.presentedViewController?.view ?? UI.MainController.view) {
					
					lc_frame.origin = .init(x: lc_frame.midX, y: lc_frame.midY)
					lc_frame.size = .zero
					popoverPresentationController?.sourceRect = lc_frame
				}
			}
			else if let popoverSourceBarButtonItem = popoverSourceBarButtonItem {
				
				popoverPresentationController?.barButtonItem = popoverSourceBarButtonItem
			}
			
			dismissIndicatorView.isHidden = true
			
			containerView.snp.makeConstraints { make in
				
				make.edges.equalTo(view)
			}
			
			UI.MainController.present(self, animated: false) {
				
				self.preferredContentSize = .init(width: 0, height: 1)
				self.preferredContentSize = .init(width: 0, height: self.contentStackView.frame.size.height + (4*UI.Margins))
				
				completion?()
			}
		}
	}
	
	@discardableResult public static func present(_ error:Error, handler:(()->Void)? = nil) -> LY_Alert_Controller {
		
		let viewController:LY_Alert_Controller = .init()
		viewController.titleLabel.text = String(key: "alert.error.title")
		viewController.add(UIImage(named: "placeholder_error"))
		viewController.add(error.localizedDescription)
		if let handler = handler {
			
			viewController.addButton(title: String(key: "placeholder.error.button")) { _ in
				
				viewController.close() {
					
					handler()
				}
			}
		}
		viewController.addDismissButton()
		viewController.present()
		return viewController
	}
	
	public static func presentLoading() -> LY_Alert_Controller {
		
		let viewController:LY_Alert_Controller = .init()
		viewController.backgroundView.isUserInteractionEnabled = false
		viewController.titleLabel.text = String(key: "alert.loading.title")
		viewController.add(UIImage(named: "placeholder_loading"))
		viewController.add(String(key: "alert.loading.content"))
		viewController.present()
		
		return viewController
	}
	
	public func close(_ completion:(()->Void)? = nil) {
		
		UIView.animate(0.3) {
			
			self.containerView.transform = .init(translationX: 0, y: 3*UI.Margins)
			self.containerView.alpha = 0.0
			self.backgroundView.alpha = 0.0
			
		} _: {
			
			self.presentingViewController?.dismiss(animated: false) { [weak self] in
				
				self?.dismissHandler?()
				completion?()
			}
		}
	}
	
	public func add(_ view:UIView) {
		
		contentStackView.addArrangedSubview(view)
	}
	
	@discardableResult public func add(_ string:String?) -> LY_Label {
		
		let label:LY_Label = .init(string)
		label.textAlignment = .center
		add(label)
		
		return label
	}
	
	@discardableResult public func add(_ image:UIImage?) -> UIImageView {
		
		let imageView:UIImageView = .init(image: image)
		imageView.contentMode = .scaleAspectFit
		
		add(imageView)
		
		imageView.snp.makeConstraints { (make) in
			make.height.equalTo(10*UI.Margins)
		}
		
		contentStackView.setCustomSpacing(2*contentStackView.spacing, after: imageView)
		
		return imageView
	}
	
	@discardableResult public func addButton(title:String, subtitle:String? = nil,image:UIImage? = nil, _ handler:LY_Button.Handler = nil) -> LY_Button {
		
		let button:LY_Button = .init(title,handler)
		button.subtitle = subtitle
		button.image = image
		add(button)
		return button
	}
	
	@discardableResult public func addCancelButton(_ handler:LY_Button.Handler = nil) -> LY_Button {
		
		let button:LY_Button = addButton(title: String(key: "alert.cancel.button")) { [weak self] button in
			
			self?.close({
				
				handler?(button)
			})
			
		}
		button.style = .transparent
		button.titleFont = Fonts.Content.Text.Regular.withSize(Fonts.Button.Title.pointSize)
		button.configuration?.contentInsets = .zero
		button.snp.makeConstraints { make in
			
			make.size.equalTo(2*UI.Margins)
		}
		return button
	}
	
	@discardableResult public func addDismissButton(_ handler:LY_Button.Handler = nil) -> LY_Button {
		
		let button:LY_Button = addButton(title: String(key: "alert.dismiss.button")) { [weak self] button in
			
			self?.close({
				
				handler?(button)
			})
		}
		button.style = .tinted
		let inset = UI.Margins
		button.configuration?.contentInsets = .init(top: inset, leading: inset, bottom: inset, trailing: inset)
		return button
	}
}

extension LY_Alert_Controller : UIScrollViewDelegate {
	
	public func scrollViewDidScroll(_ scrollView: UIScrollView) {
		
		scrollView.contentOffset.x = 0
	}
}

extension LY_Alert_Controller : UIPopoverPresentationControllerDelegate {
	
	public func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
		
		return .none
	}
}
