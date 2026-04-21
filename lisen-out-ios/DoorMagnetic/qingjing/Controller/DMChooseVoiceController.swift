//
//  DMChooseVoiceController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/17.
//

import UIKit

class DMChooseVoiceController: DMBaseController {

    var device: DMSceneDeviceModel? {
        didSet {

        }
    }
    
    var model: DMVoiceTypeModel? {
        didSet {
            chooseView.model = model
        }
    }
    var sceneVoiceId: Int? {
        didSet {
            chooseView.sceneVoiceId = sceneVoiceId
        }
    }

    var chooseResult: ((DMVoiceModel?) -> Void)?

    
    var isLeft = true
    
    override func viewDidLoad() {
        super.viewDidLoad()

        createSubView()
        
        leftBtnAction()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        DMAudioPlayer.shared.stopAudio()
    }
    
    lazy var leftBtn: DMBgView = {
        let view = DMBgView()
        view.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(leftBtnAction))
        view.addGestureRecognizer(tap)
        return view
    }()
    
    lazy var leftlab = UILabel(text: "scene_edit_choose_voice".localized, font: .boldSystemFont(ofSize: 15), textColor: .white)


    lazy var rightBtn: DMBgView = {
        let view = DMBgView()
        view.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(rightBtnAction))
        view.addGestureRecognizer(tap)
        return view
    }()
    lazy var rightlab = UILabel(text: "scene_edit_record".localized, font: .boldSystemFont(ofSize: 15), textColor: .white)
    
    lazy var chooseView = DMChooseVoiceView()
    lazy var recordView = DMRecordVoiceView()
}

extension DMChooseVoiceController {
    @objc func leftBtnAction() {
        isLeft = true
        leftBtn.backgroundColor = DM5390BC
        leftlab.textColor = .white
        
        rightBtn.backgroundColor = .white
        rightlab.textColor = DM5390BC
        
        chooseView.isHidden = false
        recordView.isHidden = true
    }
    
    @objc func rightBtnAction() {
        isLeft = false
        
        leftBtn.backgroundColor = .white
        leftlab.textColor = DM5390BC
        
        rightBtn.backgroundColor = DM5390BC
        rightlab.textColor = .white
        
        chooseView.isHidden = true
        recordView.isHidden = false
    }
}


extension DMChooseVoiceController {
    func createSubView() {
        title = "scene_edit_choose_voice".localized
        addBgView()
        
        leftlab.textAlignment = .center
        rightlab.textAlignment = .center

        view.addSubview(leftBtn)
        view.addSubview(rightBtn)
        
        view.addSubview(chooseView)
        view.addSubview(recordView)

        leftBtn.addSubview(leftlab)
        rightBtn.addSubview(rightlab)
        
        leftBtn.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(kNaviHeight + 6)
            make.leading.equalToSuperview().offset(40)
            make.width.equalTo((kScreenWidth - 120) / 2.0)
            make.height.equalTo(45)
        }
        rightBtn.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(kNaviHeight + 6)
            make.trailing.equalToSuperview().offset(-40)
            make.width.equalTo((kScreenWidth - 120) / 2.0)
            make.height.equalTo(45)
        }
        leftlab.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        rightlab.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        chooseView.snp.makeConstraints { make in
            make.top.equalTo(leftBtn.snp.bottom).offset(28)
            make.leading.bottom.trailing.equalToSuperview()
        }
        recordView.snp.makeConstraints { make in
            make.top.equalTo(leftBtn.snp.bottom).offset(28)
            make.leading.bottom.trailing.equalToSuperview()
        }
        
        chooseView.chooseResult = { [weak self] result in
            self?.chooseResult?(result)
            self?.navigationController?.popViewController(animated: true)
        }
        recordView.chooseResult = { [weak self] result in
            self?.chooseResult?(result)
            self?.navigationController?.popViewController(animated: true)
        }
    }
    
}
