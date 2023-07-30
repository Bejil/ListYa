//
//  LY_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 19/03/2023.
//

import Foundation
import UIKit

public class LY_ViewController: UIViewController {
	
	public override var preferredStatusBarStyle: UIStatusBarStyle {
		
		return .darkContent
	}
	public var isModal:Bool = false {
		
		didSet {
			
			if navigationController?.viewControllers.count ?? 0 < 2 {
				
				navigationItem.leftBarButtonItem = isModal ? .init(systemItem: .close, primaryAction: .init() { [weak self] _ in
					
					self?.dismiss()
					
				}) : nil
			}
		}
	}
	public lazy var placeholderView:LY_Placeholder_View = .init()
	
	public override func loadView() {
		
		super.loadView()
		
		modalPresentationCapturesStatusBarAppearance = true
		navigationItem.largeTitleDisplayMode = .always
		setNeedsStatusBarAppearanceUpdate()
		view.backgroundColor = Colors.Background.View
		
		view.addSubview(placeholderView)
		placeholderView.snp.makeConstraints { make in
			
			make.edges.equalTo(view.safeAreaLayoutGuide)
		}
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		setNeedsStatusBarAppearanceUpdate()
	}
	
	public override func viewWillDisappear(_ animated: Bool) {
		
		super.viewWillDisappear(animated)
		
		UIApplication.hideKeyboard()
	}
	
	public func dismiss() {
		
		dismiss(animated: true)
	}
	
	public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
		
		super.traitCollectionDidChange(previousTraitCollection)
		
		setNeedsStatusBarAppearanceUpdate()
	}
}
