	//
	//  LY_Speech_ViewController.swift
	//  ListYa
	//
	//  Created by BLIN Michael on 29/03/2023.
	//

import Foundation
import UIKit
import Speech

public class LY_Speech_ViewController : LY_ViewController {
	
	public var handler:(([LY_List.Consumable]?)->Void)?
	private lazy var tagsView:LY_TagsView = {
		
		$0.isCentered = true
		return $0
		
	}(LY_TagsView())
	private var consumables:[LY_List.Consumable] = .init()
	private lazy var speechRecognizer:LY_SpeechRecognizer = {
		
		$0.handler = { [weak self] string in
			
			if let string = string, !(self?.tagsView.items.contains(where: { $0.title == string }) ?? false), let consumable = LY_Recipe_WordTagger.shared.consumable(string) {
				
				self?.consumables.append(consumable)
				
				let tag:LY_TagsView.Item = .init()
				tag.title = consumable.fullName
				
				let imageView:LY_ImageView = .init(image: UIImage(systemName: "xmark.circle.fill"))
				imageView.tintColor = .white
				imageView.contentMode = .scaleAspectFit
				imageView.snp.makeConstraints { make in
					make.size.equalTo(1.5*UI.Margins)
				}
				tag.leftView = imageView
				
				tag.handler = { [weak self] _, item, _ in
					
					if let item = item {
						
						self?.consumables.removeAll(where: { $0.fullName == item.title })
						self?.tagsView.delete(tag)
					}
				}
				self?.tagsView.add(tag)
				
				self?.button.pulse()
				UIApplication.feedBack(.Success)
				
				self?.validateButton?.isHidden = false
			}
		}
		return $0
		
	}(LY_SpeechRecognizer())
	private lazy var button:LY_Button = {
		
		$0.isPrimary = false
		$0.image = UIImage(systemName: "mic")?.applyingSymbolConfiguration(.init(scale: .large))
		$0.configuration?.background.cornerRadius = (6*UI.Margins)/2.5
		$0.snp.makeConstraints { make in
			make.size.equalTo(6*UI.Margins)
		}
		return $0
		
	}(LY_Button() { [weak self] _ in
		
		if self?.speechRecognizer.isRunning ?? true {
			
			self?.speechRecognizer.stop()
			
			self?.waveView.isHidden = true
			self?.button.image = UIImage(systemName: "mic")?.applyingSymbolConfiguration(.init(scale: .large))
			self?.button.configuration?.background.cornerRadius = (6*UI.Margins)/2.5
		}
		else {
			
			self?.speechRecognizer.start(false, { [weak self] status in
				
				if status {
					
					self?.waveView.isHidden = false
					self?.button.image = UIImage(systemName: "square.fill")?.applyingSymbolConfiguration(.init(scale: .large))
					self?.button.configuration?.background.cornerRadius = (6*UI.Margins)/2.5
				}
			})
		}
	})
	private lazy var waveView:LY_Speech_Wave_View = {
		
		$0.isHidden = true
		$0.backgroundColor = .clear
		$0.waveColor = Colors.Secondary.withAlphaComponent(0.25)
		return $0
		
	}(LY_Speech_Wave_View())
	private var waveTimer:Timer?
	private var waveChange:CGFloat = 0.01
	private var validateButton:LY_Button?
	
	deinit {
		
		waveTimer?.invalidate()
		waveTimer = nil
	}
	
	public override func loadView() {
		
		super.loadView()
		
		let imageView:UIImageView = .init(image: UIImage(named: "view_background"))
		imageView.contentMode = .scaleAspectFill
		imageView.tintColor = Colors.Content.Text.withAlphaComponent(0.025)
		view.insertSubview(imageView, belowSubview: placeholderView)
		imageView.snp.makeConstraints { make in
			make.size.equalToSuperview()
		}
		
		let closeButton:UIButton = .init(type: .close)
		closeButton.addAction(.init(handler: { [weak self] _ in
			
			self?.dismiss()
			
		}), for: .touchUpInside)
		view.addSubview(closeButton)
		closeButton.snp.makeConstraints { make in
			make.top.left.equalTo(view.safeAreaLayoutGuide).inset(UI.Margins)
		}
		
		placeholderView.title = String(key: "speech.placeholder.title")
		placeholderView.image = UIImage(named: "placeholder_speech")
		placeholderView.addLabel(String(key: "speech.placeholder.label"))
		placeholderView.contentStackView.addArrangedSubview(tagsView)
		
		let lc_view:UIView = .init()
		lc_view.addSubview(waveView)
		waveView.snp.makeConstraints { make in
			make.edges.equalToSuperview()
		}
		
		lc_view.addSubview(button)
		button.snp.makeConstraints { make in
			make.top.bottom.centerX.equalToSuperview()
		}
		
		placeholderView.contentStackView.addArrangedSubview(lc_view)
		
		validateButton = placeholderView.addButton(String(key: "speech.placeholder.button")) { [weak self] _ in
			
			self?.dismiss(animated: true) { [weak self] in
				
				self?.handler?(self?.consumables)
			}
		}
		validateButton?.isHidden = true
		
		waveTimer = Timer.scheduledTimer(withTimeInterval: 0.009, repeats: true, block: { [weak self] _ in
			
			if self?.waveView.amplitude ?? 0.0 <= self?.waveView.idleAmplitude ?? 0.0 || self?.waveView.amplitude ?? 0.0 > 1.0 {
				
				self?.waveChange *= -1.0
			}
			
			self?.waveView.amplitude += self?.waveChange ?? 0.01
		})
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		if !speechRecognizer.isRunning {
			
			button.sendActions(for: .touchUpInside)
		}
	}
	
	public override func viewWillDisappear(_ animated: Bool) {
		
		super.viewWillDisappear(animated)
		
		if speechRecognizer.isRunning {
			
			button.sendActions(for: .touchUpInside)
		}
	}
}
