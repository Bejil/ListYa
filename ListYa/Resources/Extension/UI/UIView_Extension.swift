//
//  UIView_Extension.swift
//  ListYa
//
//  Created by BLIN Michael on 26/04/2021.
//

import UIKit
import SnapKit

extension UIView {
	
	static func animate(_ duration:TimeInterval? = 0.3, _ animations:@escaping (()->Void), _ completion: (()->Void)? = nil) {
		
		UIView.animate(withDuration: duration ?? 0.3, delay: 0.0, options: [.allowUserInteraction,.curveEaseInOut], animations: animations) { state in
			
			completion?()
		}
	}
	
	func showLoadingIndicatorView() {
		
		showLoadingIndicatorView(blurBackground: true)
	}
	
	func showLoadingIndicatorView(blurBackground:Bool, color:UIColor? = nil) {
		
		dismissLoadingIndicatorView()
		
		DispatchQueue.main.async {
			
			var view:UIView = self
			
			if let visualEffectView = self as? UIVisualEffectView {
				
				view = visualEffectView.contentView
			}
			
			let visualEffectView:UIVisualEffectView = .init()
			if blurBackground {
				
				visualEffectView.effect = UIBlurEffect.init(style: self.traitCollection.userInterfaceStyle == .light ? .extraLight : .dark)
			}
			visualEffectView.accessibilityLabel = "loadingView"
			view.addSubview(visualEffectView)
			
			let activityIndicatorView:UIActivityIndicatorView = .init()
			if #available(iOS 13, *) {
				activityIndicatorView.style = .medium
			}
			else{
				activityIndicatorView.style = self.traitCollection.userInterfaceStyle == .light ? .gray : .white
			}
			activityIndicatorView.color = color
			activityIndicatorView.startAnimating()
			visualEffectView.contentView.addSubview(activityIndicatorView)
			
			visualEffectView.snp.makeConstraints { (make) in
				make.edges.equalToSuperview()
			}
			
			activityIndicatorView.snp.makeConstraints { (make) in
				make.centerX.centerY.equalToSuperview()
			}
		}
	}
	
	func dismissLoadingIndicatorView() {
		
		DispatchQueue.main.async {
			
			var view:UIView = self
			
			if let visualEffectView = self as? UIVisualEffectView {
				
				view = visualEffectView.contentView
			}
			
			view.subviews.first(where: {$0.accessibilityLabel == "loadingView"})?.removeFromSuperview()
		}
	}
	
	@discardableResult func showPlaceholder(_ style:LY_Placeholder_View.Style? = nil, _ error:Error? = nil, _ handler:LY_Button.Handler = nil) -> LY_Placeholder_View {
		
		dismissPlaceholder()
			
		let view:UIView = (self as? UIVisualEffectView)?.contentView ?? self
		
		let placeholderView:LY_Placeholder_View = .init(style,error,handler)
		placeholderView.accessibilityLabel = "placeholderView"
		placeholderView.backgroundColor = Colors.Background.View
		view.addSubview(placeholderView)

		placeholderView.snp.makeConstraints { make in

			make.top.right.left.equalTo(view.safeAreaLayoutGuide)
			make.bottom.equalTo(view.keyboardLayoutGuide.snp.top)
		}
		
		return placeholderView
	}
	
	func dismissPlaceholder() {
		
		let view:UIView = (self as? UIVisualEffectView)?.contentView ?? self
		view.subviews.first(where: {$0.accessibilityLabel == "placeholderView"})?.removeFromSuperview()
	}
	
	enum LinePosition {
		
		case top, bottom, leading, trailing, center
	}
	
	@discardableResult func addLine(position:LinePosition, color:UIColor? = Colors.Content.Text.withAlphaComponent(0.1), width:Double = 1.0) -> UIView {
		
		let view:UIView = .init()
		view.backgroundColor = color
		addSubview(view)
		
		view.snp.makeConstraints { make in
			
			let topBottomConstraint = {
				
				make.left.right.equalToSuperview()
				make.height.equalTo(width)
			}
			
			let centerConstraint = {
				
				make.left.right.centerY.equalToSuperview()
				make.height.equalTo(width)
			}
			
			let leftRightConstraint = {
				
				make.top.equalToSuperview()
				make.bottom.equalToSuperview()
				make.width.equalTo(width)
			}
			
			switch position {
			case .top:
				topBottomConstraint()
				make.top.equalToSuperview()
			case .bottom:
				topBottomConstraint()
				make.bottom.equalToSuperview()
			case .leading:
				leftRightConstraint()
				make.leading.equalToSuperview()
			case .trailing:
				leftRightConstraint()
				make.trailing.equalToSuperview()
			case .center:
				centerConstraint()
			}
		}
		
		return view
	}
	
	func pulse(_ color:UIColor = Colors.Primary){
		
		superview?.layoutIfNeeded()
		
		let pulseView:UIView = .init()
		pulseView.backgroundColor = color.withAlphaComponent(0.25)
		pulseView.layer.cornerRadius = frame.size.width/2
		pulseView.layer.borderColor = color.cgColor
		pulseView.layer.borderWidth = 2.0
		pulseView.alpha = 0.0
		pulseView.transform = .init(scaleX: 0.01, y: 0.01)
		pulseView.clipsToBounds = true
		addSubview(pulseView)
		
		pulseView.snp.makeConstraints { (make) in
			make.centerX.centerY.width.equalTo(self)
			make.height.equalTo(snp.width)
		}
		
		let pulseDuration:TimeInterval = 0.3
		
		UIView.animate(withDuration: pulseDuration, delay: 0.0, options: [.curveEaseInOut, .allowUserInteraction], animations: {
			
			pulseView.transform = .init(scaleX: 2.0, y: 2.0)
			
		}, completion: nil)
		
		UIView.animate(withDuration: pulseDuration/2, delay: 0.0, options: [.curveEaseInOut, .allowUserInteraction], animations: {
			
			pulseView.alpha = 0.5
			self.transform = .init(scaleX: 1.15, y: 1.15)
			
		}) { (finished) in
			
			UIView.animate(withDuration: pulseDuration/2, delay: 0.0, options: [.curveEaseInOut, .allowUserInteraction], animations: {
				
				pulseView.alpha=0.0;
				
				self.transform = .identity
				
			}) { (finished) in
				
				pulseView.removeFromSuperview()
			}
		}
	}
	
	func jiggle() {
		
		let amplitude: Float = 7.0 // degrees
		let r = (Float(arc4random()) / Float(RAND_MAX)) - 0.5
		let angleInDegrees = amplitude * (1.0 + r * 0.1)
		let animationRotate = angleInDegrees / 180.0 * .pi
		
		let duration: TimeInterval = 0.1
		let animation = CABasicAnimation(keyPath: "transform.rotation")
		animation.duration = CFTimeInterval(duration)
		animation.isAdditive = true
		animation.autoreverses = true
		animation.repeatCount = 5
		animation.fromValue = NSNumber(value: -animationRotate)
		animation.toValue = NSNumber(value: animationRotate)
		animation.timeOffset = CFTimeInterval((Float(arc4random()) / Float(RAND_MAX)) * Float(duration))
		layer.add(animation, forKey: "jiggle")
	}
}
