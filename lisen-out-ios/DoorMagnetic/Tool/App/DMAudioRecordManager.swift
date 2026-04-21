//
//  DMAudioRecordManager.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/10.
//

import UIKit
import AVFoundation


class DMAudioRecordManager: NSObject {
    
    static let shared = DMAudioRecordManager()
    
    //定时器线程，循环监测录音的
    var volumeTimer:Timer?
    var recordProgress: ((TimeInterval) -> ())?
    var recordFail: (() -> ())?

    let configDic = [
        AVSampleRateKey: NSNumber(value: 16000),//采样率
        AVEncoderBitRateKey:NSNumber(value: 16000),
        AVFormatIDKey: NSNumber(value: kAudioFormatLinearPCM),//音频格式
        AVNumberOfChannelsKey: NSNumber(value: 1),//通道数
        AVLinearPCMBitDepthKey:NSNumber(value: 16),
        AVEncoderAudioQualityKey: NSNumber(value: AVAudioQuality.max.rawValue)//录音质量
    ]
    
    var recorder: AVAudioRecorder?
    
    func reset() {
        recordProgress?(0)
        stop()
        recorder?.deleteRecording()
    }
    
    func record(isStart: Bool = true) {
        
        try? AVAudioSession.sharedInstance().setCategory(AVAudioSession.Category.playAndRecord)
        try? AVAudioSession.sharedInstance().setActive(true)

        let path = (NSTemporaryDirectory() as NSString).appendingPathComponent("\(UUID.init().uuidString).caf")
        let url = URL(fileURLWithPath: path)

        self.recorder = try? AVAudioRecorder(url: url, settings: configDic)
        self.recorder?.prepareToRecord()
        self.recorder?.record()

        if !isStart {
            self.stop()
            return
        }
        //启动定时器，定时更新录音音量
        volumeTimer = Timer.scheduledTimer(timeInterval: 0.1, target: self,
                                           selector: #selector(volumeTimerAction),
                                           userInfo: nil, repeats: true)
        volumeTimer?.fire()
    }
    
    @objc func volumeTimerAction() {
        recordProgress?(recorder?.currentTime ?? 0)
        if recorder?.currentTime ?? 0 >= 10 {
            stop()
        }
    }
    
    func stop() {
        // 失败
        if recorder?.currentTime ?? 0 < 1 {
            recordProgress?(0)
            recordFail?()
            recorder?.deleteRecording()
        }
        //停止录音
        recorder?.stop()
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setCategory(AVAudioSession.Category.playback)
        try? audioSession.setActive(true)
        //暂停定时器
        volumeTimer?.invalidate()
        volumeTimer = nil
    }
    
    func play() {
        DMAudioPlayer.shared.playWithUrl(url: recorder?.url)
    }
    
    func getRecordUrl() -> URL? {
        return recorder?.url
    }
    
    func pause() {
        DMAudioPlayer.shared.pause()
    }
}
