//
//  LY_SpeechRecognizer.swift
//  ListYa
//
//  Created by BLIN Michael on 05/05/2023.
//

import Foundation
import Speech

public class LY_SpeechRecognizer {
	
	private var audioTimer:Timer?
	private let audioEngine = AVAudioEngine()
	private let speechRecognizer: SFSpeechRecognizer? = SFSpeechRecognizer()
	private var request = SFSpeechAudioBufferRecognitionRequest()
	private var recognitionTask: SFSpeechRecognitionTask?
	public var handler:((String?)->Void)?
	public var isRunning:Bool {
		
		return audioEngine.isRunning
	}
	
	deinit {
		
		audioTimer?.invalidate()
		audioTimer = nil
	}
	
	public func start(_ continuous:Bool = false, _ completion:((Bool)->Void)?) {
		
		LY_Authorizations.shared.askIfNeeded(.micro) { [weak self] status in
			
			if status {
				
				LY_Authorizations.shared.askIfNeeded(.vocal) { [weak self] status in
					
					if status {
						
						self?.startRecording(continuous)
						completion?(true)
					}
					else {
						
						completion?(false)
					}
				}
			}
			else {
				
				completion?(false)
			}
		}
	}
	
	private func startRecording(_ continuous:Bool) {
		
		if let myRecognizer = SFSpeechRecognizer() {
			
			if myRecognizer.isAvailable {
				
				let node = audioEngine.inputNode
				let recordingFormat = node.outputFormat(forBus: 0)
				node.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
					
					self.request.append(buffer)
				}
				
				audioEngine.prepare()
				
				do {
					
					try audioEngine.start()
					
					recognitionTask = speechRecognizer?.recognitionTask(with: request, resultHandler: { [weak self] result, error in
						
						if let result = result, !(self?.recognitionTask?.isFinishing ?? true), !(self?.recognitionTask?.isCancelled ?? true) {
							
							let bestString = result.bestTranscription.formattedString
							
							if !continuous {
								
								self?.audioTimer?.invalidate()
								self?.audioTimer = nil
								self?.audioTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { [weak self] _ in
									
									self?.handler?(bestString)
									
									self?.stop()
									self?.request = .init()
									self?.startRecording(continuous)
								}
							}
							else {
								
								var lastString:String?
								
								result.bestTranscription.segments.forEach({
									
									let indexTo = bestString.index(bestString.startIndex, offsetBy: $0.substringRange.location)
									lastString = String(bestString[indexTo...])
								})
								
								self?.handler?(lastString)
							}
						}
					})
				}
				catch {
					
					LY_Alert_Controller.present(error)
				}
			}
			else {
				
				LY_Alert_Controller.present(LY_Error(String(key: "speech.error.unavailable")))
			}
		}
		else {
			
			LY_Alert_Controller.present(LY_Error(String(key: "speech.error.unsupported")))
		}
	}
	
	public func stop() {
		
		audioTimer?.invalidate()
		audioTimer = nil
		
		recognitionTask = nil
		recognitionTask?.finish()
		
		request.endAudio()
		audioEngine.stop()
		audioEngine.inputNode.removeTap(onBus: 0)
	}
}
