//
//  DMRecordAudioPopView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/10.
//

import UIKit

class DMRecordAudioPopView: UIView {

    weak var popView: SLSlidePopView?
    var num:Int = 0
    private var isRecorded = false
    private var isPlayRecord = false
    var model: DMDeviceModel? {
        didSet {
            requestHistroyVoiceInfo()
        }
    }
    
    var histroyModel: DMVoiceModel? {
        didSet {
            self.durationView.duration = histroyModel?.duration ?? 0
        }
    }
    
    var setSuccess: (() -> ())?
    
    static func showRecordAudioPopView(model: DMDeviceModel?) -> DMRecordAudioPopView {
        let h = 482 + kAdaptTabHeight
        let content = DMRecordAudioPopView.init(frame: CGRect(x: 0, y: kScreenHeight - h, width: kScreenWidth, height: h))
        let popView = SLSlidePopView.init(frame: kScreenBounds, contentView: content)
        popView.contentDragDismissEnable = false
        popView.hasMaskBackgroundColor = true
        popView.showFrom(fromView: getRootControllerView()) {
            /// 请求录制权限
            DMAudioRecordManager.shared.record(isStart: false)
        }
        popView.dismissBlock = {
            NotificationCenter.default.post(name: Notification.Name(kDeviceInfoUpdateNeedRequest), object: nil,userInfo: nil)
        }
        content.popView = popView
        content.model = model
        return content
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        layer.mask = CALayer.dm_clipCornerLayer(corner: [.topLeft,.topRight], cornerRadius: kPopViewRadius, frame: self.bounds)
                
        playBtn.setTitle("voice_pause".localized, for: .selected)
        recordImg.image = UIImage(named: "record")
        
        addSubview(topLine)
        addSubview(histroyView)
        
        topLine.snp.makeConstraints { make in
            make.width.equalTo(100)
            make.height.equalTo(5)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(12)
        }
        histroyView.snp.makeConstraints { make in
            make.width.equalTo(kScreenWidth - 30)
            make.height.equalTo(116)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(50)
        }
        
        histroyView.addSubview(histroyTitle)
        histroyView.addSubview(durationView)
        histroyView.addSubview(playBtn)
        histroyView.addSubview(deleteBtn)
        histroyTitle.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(16)
            make.height.equalTo(20)
        }
        durationView.snp.makeConstraints { make in
            make.centerY.equalTo(histroyTitle)
            make.leading.equalTo(histroyTitle.snp.trailing).offset(16)
            make.height.equalTo(18)
        }
        playBtn.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.height.equalTo(22)
            make.width.equalTo(100)
            make.bottom.equalToSuperview().offset(-16)
        }
        deleteBtn.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(22)
            make.width.equalTo(100)
            make.bottom.equalToSuperview().offset(-16)
        }
        
        addSubview(timeLab)
        addSubview(againBtn)
        addSubview(progressView)
        addSubview(recordBtn)
        addSubview(closeBtn)
        addSubview(saveBtn)
        addSubview(tipLab)
        recordBtn.addSubview(recordImg)

        closeBtn.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.height.equalTo(22)
            make.width.equalTo(100)
            make.top.equalTo(histroyView.snp.bottom).offset(30)
        }
        saveBtn.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(22)
            make.width.equalTo(100)
            make.top.equalTo(histroyView.snp.bottom).offset(30)
        }
        tipLab.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(saveBtn.snp.bottom).offset(18)
        }
        
        progressView.snp.makeConstraints { make in
            make.top.equalTo(tipLab.snp.bottom).offset(10)
            make.centerX.equalToSuperview()
            make.height.equalTo(110)
            make.width.equalTo(110)
        }
        recordBtn.snp.makeConstraints { make in
            make.center.equalTo(progressView)
            make.height.equalTo(100)
            make.width.equalTo(100)
        }
        recordImg.snp.makeConstraints { make in
            make.center.equalTo(recordBtn)
            make.height.equalTo(40)
            make.width.equalTo(40)
        }
        
        timeLab.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(recordBtn.snp.bottom).offset(10)
        }
        againBtn.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(timeLab.snp.bottom).offset(30)
            make.height.equalTo(22)
            make.width.equalTo(100)
        }
        
        DMAudioRecordManager.shared.recordFail = {
            self.isRecorded = false
        }
        DMAudioRecordManager.shared.recordProgress = { time in
            print("recordProgress  \(time)")
            self.timeLab.text = "00:0\(Int(time))"
            self.progressView.setProgress(Int(time * 100))
        }
        DMAudioPlayer.shared.playingBlock = { time, pregress in
            let playUrl = DMDomin + "\(self.histroyModel?.path ?? "")"
            if playUrl == DMAudioPlayer.shared.audioPath {
                return
            }
            
            print("playingBlock  \(time)  \(pregress)")
            self.timeLab.text = "00:0\(Int(time))"
            self.progressView.setProgress(Int(time / pregress * 1000))
        }
        DMAudioPlayer.shared.completePlayBlock = { state in
            if let path = self.histroyModel?.path  {
                let playUrl = DMDomin + path
                let isEqual = playUrl == DMAudioPlayer.shared.audioPath
                if isEqual {
                    self.playBtn.isSelected = false
                } else {
                    self.recordImg.image = UIImage(named: "record_play")
                }
            } else {
                self.recordImg.image = UIImage(named: "record_play")
            }
        }
        setHistroyState(hidden: true)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    lazy var topLine = UIView(bgColor: UIColor(hexString: "#5390BC", alpha: 0.3), cornerRadius: 2.5)
    lazy var histroyView: UIView = {
        let view = UIView()
        view.layer.shadowColor = UIColor(red: 0.44, green: 0.63, blue: 0.77, alpha: 1).cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 0)
        view.layer.shadowOpacity = 0.7
        view.layer.shadowRadius = 1.5

        view.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 1)
        view.layer.cornerRadius = 5;
        view.layer.masksToBounds = false
        return view
    }()
    lazy var histroyTitle = UILabel(text: "record_pop_history".localized ,font: .boldSystemFont(ofSize: 15), textColor: DM5390BC)
    lazy var durationView = DMDurationView()
    lazy var playBtn = UIButton(
        title: "voice_play".localized,
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 12),
        bgColor: UIColor(hexString: "#5390BC", alpha: 0.2),
        cornerRadius: 11,
        target: self, action: #selector(playBtnAction)
    )
    lazy var deleteBtn = UIButton(
        title: "comm_delete".localized,
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 12),
        bgColor: UIColor(hexString: "#5390BC", alpha: 0.2),
        cornerRadius: 11,
        target: self, action: #selector(deleteBtnAction)
    )
    
    lazy var timeLab = UILabel(text: "00:00" ,font: .boldSystemFont(ofSize: 15), textColor: DM5390BC)
    
    lazy var againBtn = UIButton(
        title: "record_pop_again".localized,
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 12),
        bgColor: UIColor(hexString: "#5390BC", alpha: 0.2),
        cornerRadius: 11,
        target: self, action: #selector(againBtnAction)
    )
    lazy var progressView = DMCircleProgressView()
    lazy var recordImg = UIImageView()
    lazy var recordBtn: UILabel = {
        let lab = UILabel()
        
        lab.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(recordTapAction))
        lab.addGestureRecognizer(tap)
        
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(recordLongPressAction(_:)))
        longPress.minimumPressDuration = 1.0
        lab.addGestureRecognizer(longPress)
        return lab
    }()
    

    lazy var closeBtn = UIButton(
        title: "record_pop_close".localized,
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 12),
        bgColor: UIColor(hexString: "#5390BC", alpha: 0.2),
        cornerRadius: 11,
        target: self, action: #selector(closeBtnAction)
    )
    lazy var saveBtn = UIButton(
        title: "record_pop_save".localized,
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 12),
        bgColor: UIColor(hexString: "#5390BC", alpha: 0.2),
        cornerRadius: 11,
        target: self, action: #selector(saveBtnAction)
    )
    
    lazy var tipLab = UILabel(text: "record_pop_tip".localized ,font: .systemFont(ofSize: 18), textColor: .black)
}


extension DMRecordAudioPopView {
    @objc func againBtnAction() {
        DMAudioRecordManager.shared.reset()
        self.progressView.setProgress(0)
        isRecorded = false
        recordImg.image = UIImage(named: "record")
    }
    @objc func recordLongPressAction(_ sender:UILongPressGestureRecognizer) {
        if isRecorded == true && DMAudioRecordManager.shared.recorder?.isRecording == false { return }
        if sender.state == .began {
            isRecorded = true
            DMAudioRecordManager.shared.record()
        } else if sender.state == .ended {
            self.timeLab.text = "00:00"
            self.progressView.setProgress(0)
            DMAudioRecordManager.shared.stop()
            recordImg.image = UIImage(named: "record_play")
        }
    }
    @objc func recordTapAction() {
        if isRecorded == false {
            return
        }
        DMAudioRecordManager.shared.play()
        self.recordImg.image = UIImage(named: "record_pause")
    }
    @objc func closeBtnAction() {
        self.popView?.dismiss()
    }
    @objc func saveBtnAction() {
        self.popView?.dismiss()
        DMNetManager.shared.upload(cafUrl: DMAudioRecordManager.shared.getRecordUrl()) { model in
            if let fileName = model?.fileName {
                self.requestAddVoice(fileName: fileName)
            }
        } failure: { error in
            
        }
    }
    // 开始 修改快捷录音
    private func requestAddVoice(fileName: String) {
        let params: [String : Any] = [
            "name": "快捷录音",
            "path": fileName,
            "userid": DMAccountManager.shared.user?.userId ?? 0
        ]
        DMNetManager.shared.post(postAddVoice, params: params) { dic in
            if let model = DMAddVoiceDataModel.deserialize(from: dic) {
                self.requestAddScene(model: model.data)
            }
        } failure: { error in
            
        }
    }
    private func requestAddScene(model: DMVoiceModel?) {
        // 增加情景
        var params: [String : Any] = [
            "voiceId": model?.id ?? 0,
            "name": "快捷录音",
            "loops": "1,2,3,4,5,6,7",
            "startTime": "01:00",
            "endTime": "23:59",
            "equipmentId": self.model?.id ?? 0,
            "type": "1",
            "characteristic":"0"
        ]
        var url = ""
        if let id = self.model?.getQuickRecordingScene()?.id {
            params["id"] = id
            url = postEditScene
        } else {
            url = postAddScene
        }
        DMNetManager.shared.post(url, params: params) { dic in
            if let model = DMBaseModel.deserialize(from: dic), model.success == true {
                self.postEditDeviceRequest()
            }
        } failure: { error in
            
        }
    }
    func postEditDeviceRequest() {
        self.model?.weatherState = "1"
        self.model?.limitNumberState = "1"
        self.model?.alarmState = "1"
        self.model?.quickRecording = "0"
        guard let id = self.model?.id else { return }
        let params: [String : Any] = [
            "id": id,
            "weatherState": model?.weatherState ?? "1",
            "limitNumberState": model?.limitNumberState ?? "1",
            "alarmState": model?.alarmState ?? "1",
            "quickRecording": model?.quickRecording ?? "1"
        ]
        DMNetManager.shared.post(postEditDevice, params: params) { data in
            if let model = DMBaseModel.deserialize(from: data) {
                if model.success == true {
                    self.setSuccess?()
                    NotificationCenter.default.post(name: Notification.Name(kDeviceInfoUpdateNeedRequest), object: nil,userInfo: nil)
                    IDToast.id_show(msg: "comm_success".localized)
                } else if model.msg != nil {
                    IDToast.id_show(msg: (model.msg)!)
                }
            }
        } failure: { error in
            
        }
    }
    
    
    @objc func playBtnAction() {
        playBtn.isSelected = !playBtn.isSelected
        guard let path = histroyModel?.path else {
            return
        }
        let playUrl = DMDomin + path
        let isEqual = playUrl == DMAudioPlayer.shared.audioPath
        if playBtn.isSelected {
            if isEqual {
                DMAudioPlayer.shared.play()
            } else {
                DMAudioPlayer.shared.playWithPath(path: playUrl)
            }
        } else {
            DMAudioPlayer.shared.pause()
        }
    }
    @objc func deleteBtnAction() {
        let url = getDeleteVoice + "\(histroyModel?.id ?? 0)"
        DMNetManager.shared.get(url, params: nil) { dic in
            if let model = DMAddVoiceDataModel.deserialize(from: dic) {
                if model.success == true  {
                    self.setHistroyState(hidden: true)
                    guard let path = self.histroyModel?.path else {
                        return
                    }
                    let playUrl = DMDomin + path
                    if playUrl == DMAudioPlayer.shared.audioPath {
                        DMAudioPlayer.shared.destroyPlayer()
                    }
                    
                }  else if let msg = model.msg {
                    IDToast.id_show(msg: msg)
                }
            } else {
                IDToast.id_show(msg: "comm_failure".localized)
            }
        } failure: { error in
            IDToast.id_show(msg: "comm_failure".localized)
        }
    }
    
    private func requestHistroyVoiceInfo() {
        guard let voiceId = model?.getQuickRecordingScene()?.voiceId else {
            return
        }
        if voiceId == 0 { return }
        let url = getVoiceInfo + "\(voiceId)"
        DMNetManager.shared.get(url, params: nil) { dic in
            if let model = DMAddVoiceDataModel.deserialize(from: dic) {
                if let _ = model.data?.path {
                    self.histroyModel = model.data
                    self.setHistroyState(hidden: false)
                } else {
                    self.setHistroyState(hidden: true)
                }
            } else {
                self.setHistroyState(hidden: true)
            }
        } failure: { error in
            
        }
    }
    
    private func setHistroyState(hidden: Bool) {
        durationView.isHidden = hidden
        playBtn.isHidden = hidden
        deleteBtn.isHidden = hidden
    }
}
