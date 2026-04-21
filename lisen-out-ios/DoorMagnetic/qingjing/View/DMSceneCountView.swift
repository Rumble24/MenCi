//
//  DMSceneCountView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/17.
//

import UIKit

class DMSceneCountView: UIView {

    var device: DMSceneDeviceModel? {
        didSet {
            deviewNameView.subLabel.text = device?.name
        }
    }
    
    var model: DMVoiceTypeModel? {
        didSet {
            // "type":"1",// 分类（0按次、1定时）
            if model?.tscene?.type == "0" {
                // "startTime":"00:03"
                if let time = model?.tscene?.startTime {
                    self.timeView.subLabel.text = time
                    self.chooseTime = true
                }
                // "loops"
                self.countView.num = Int(model?.tscene?.loops ?? "1") ?? 1
                self.countView.setCountLabText()
                // "voiceId":214,
                requestVoiceInfo()
            }
            if let name = model?.tscene?.name {
                self.nameView.subLabel.text = name
            } else {
                self.nameView.subLabel.text = model?.name
            }
            if model?.isCreate == true {
                self.nameView.subLabel.text = ""
                nameView.subLabel.isEnabled = true
                nameView.subLabel.placeholder = "scene_edit_name_place".localized
            }
        }
    }
    
    var voice: DMVoiceModel? {
        didSet {
            self.chooseView.subLabel.text = voice?.name
        }
    }
    
    var chooseTime = false
    var addSuccess: (() -> ())?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        createSubView()
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    lazy var nameView = DMSceneEditCell()
    lazy var timeView = DMSceneEditCell()

    lazy var deviewNameView = DMSceneEditCell()
    lazy var countView = DMSceneEditCell()
    lazy var chooseView = DMSceneEditCell()

    private lazy var okBtn = UIButton(
        title: "comm_yes".localized,
        titleColor: .white,
        font: UIFont.mediumFont(ofSize: 18),
        bgColor: DM5390BC,
        cornerRadius: 5,
        target: self, action: #selector(okBtnAction)
    )
    
    private func requestVoiceInfo() {
        guard let voiceId = model?.tscene?.voiceId else {
            return
        }
        if voiceId == 0 { return }
        let url = getVoiceInfo + "\(voiceId)"
        DMNetManager.shared.get(url, params: nil) { dic in
            if let model = DMAddVoiceDataModel.deserialize(from: dic) {
                if let _ = model.data?.path {
                    self.voice = model.data
                }
            }
        } failure: { error in
            
        }
    }
}

extension DMSceneCountView {
    @objc func chooseTimeAction() {
        nameView.subLabel.resignFirstResponder()
        let pickView = DMDatePickerView.showDatePickerView(type: .KDatePickerSecond, selectRow: timeView.subLabel.text )
        pickView.sucessReturnB = { [weak self] (date: String) in
            self?.timeView.subLabel.text = date
            self?.chooseTime = true
        }
    }
    @objc func chooseVoiceAction() {
        nameView.subLabel.resignFirstResponder()
        let vc = DMChooseVoiceController()
        vc.model = model
        vc.device = device
        if let vocie = self.voice {
            vc.sceneVoiceId = vocie.id
        } else {
            vc.sceneVoiceId = model?.tscene?.voiceId
        }
        vc.chooseResult = { [weak self] result in
            self?.voice = result
        }
        UIViewController.pushViewController(vc, animated: true)
    }

    @objc func okBtnAction() {
        if model?.isCreate == true || self.model?.tscene?.id == nil {
            requestAddScene()
        } else {
            requestEditScene()
        }
    }
    
    func requestAddScene() {
        guard let name = nameView.subLabel.text, name.count > 0 else {
            IDToast.id_show(msg: "scene_edit_scene_name_tip".localized)
            return
        }
        if self.chooseTime == false {
            IDToast.id_show(msg: "scene_edit_choose_time_tip".localized)
            return
        }
        guard let voiceId = self.voice?.id else {
            IDToast.id_show(msg: "scene_edit_choose_voice_tip".localized)
            return
        }
        var _name = name
        if let remark = self.model?.remark {
            _name = remark
        }
        // 增加情景
        let params: [String : Any] = [
            "name": _name,
            "startTime": timeView.subLabel.text ?? "",
            "loops": countView.num,
            "type": "0",
            "characteristic":"1",
            "voiceId": voiceId,
            "equipmentId": self.device?.equipmentid ?? 0,
        ]
        DMNetManager.shared.post(postAddScene, params: params) { dic in
            if let model = DMBaseModel.deserialize(from: dic), model.success == true {
                self.addSuccess?()
                NotificationCenter.default.post(name: Notification.Name(kCreateScence), object: nil,userInfo: nil)
            }
        } failure: { error in
            
        }
    }
    
    func requestEditScene() {
        if self.chooseTime == false {
            IDToast.id_show(msg: "scene_edit_choose_time_tip".localized)
            return
        }
        guard let voiceId = self.voice?.id else {
            IDToast.id_show(msg: "scene_edit_choose_voice_tip".localized)
            return
        }
        guard let id = self.model?.tscene?.id else {
            return
        }
        // 增加情景
        // remark不为空的是默认的
        // 默认的5个模式在保存和修改时，提交表单中的name用图标json的remark字段，页面显示用name字段
        var name = self.nameView.subLabel.text ?? ""
        if let remark = self.model?.remark {
            name = remark
        }
        let params: [String : Any] = [
            "id": id,
            "name": name,
            "startTime": timeView.subLabel.text ?? "",
            "loops": countView.num,
            "type": "0",
            "characteristic":"1",
            "voiceId": voiceId,
            "equipmentId": self.device?.equipmentid ?? 0,
        ]
        DMNetManager.shared.post(postEditScene, params: params) { dic in
            if let model = DMBaseModel.deserialize(from: dic), model.success == true {
                self.addSuccess?()
                NotificationCenter.default.post(name: Notification.Name(kCreateScence), object: nil,userInfo: nil)
            }
        } failure: { error in
            
        }
    }
}

extension DMSceneCountView {
    func createSubView() {
        nameView.titleLabel.text = "scene_edit_scene_name".localized
        timeView.titleLabel.text = "scene_edit_choose_time".localized
        deviewNameView.titleLabel.text = "scene_edit_device_name".localized
        countView.titleLabel.text = "scene_edit_play_count".localized
        chooseView.titleLabel.text = "scene_edit_choose_voice".localized
        
        deviewNameView.subLabel.textAlignment = .right
        deviewNameView.subLabel.textColor = .black
        timeView.subLabel.text = "scene_edit_choose_time_tip".localized
        
        chooseView.subLabel.textAlignment = .right
        
        addSubview(nameView)
        addSubview(timeView)
        addSubview(deviewNameView)
        addSubview(countView)
        addSubview(chooseView)
        addSubview(okBtn)

        nameView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(55)
        }
        timeView.snp.makeConstraints { make in
            make.top.equalTo(nameView.snp.bottom).offset(5)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(55)
        }
        deviewNameView.snp.makeConstraints { make in
            make.top.equalTo(timeView.snp.bottom).offset(5)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(55)
        }
        countView.snp.makeConstraints { make in
            make.top.equalTo(deviewNameView.snp.bottom).offset(5)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(55)
        }
        chooseView.snp.makeConstraints { make in
            make.top.equalTo(countView.snp.bottom).offset(5)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(55)
        }
        okBtn.snp.makeConstraints { make in
            make.top.equalTo(chooseView.snp.bottom).offset(28)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(55)
        }
        
        chooseView.addSubview(chooseView.rowImage)
        chooseView.rowImage.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.width.equalTo(11)
            make.height.equalTo(19)
        }
        chooseView.subLabel.snp.remakeConstraints { make in
            make.leading.equalTo(chooseView.titleLabel.snp.trailing).offset(16)
            make.trailing.equalTo(chooseView.rowImage.snp.leading).offset(-8)
            make.centerY.equalToSuperview()
        }
        
        timeView.isUserInteractionEnabled = true
        let tap1 = UITapGestureRecognizer.init(target: self, action: #selector(chooseTimeAction))
        timeView.addGestureRecognizer(tap1)
        
        chooseView.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(chooseVoiceAction))
        chooseView.addGestureRecognizer(tap)
        
        countView.addChooseNumView()
    }
}
