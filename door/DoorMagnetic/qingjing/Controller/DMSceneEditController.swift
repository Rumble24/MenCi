//
//  DMSceneEditController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/17.
//

import UIKit

class DMSceneEditController: DMBaseController {

    var device: DMSceneDeviceModel? {
        didSet {
            countView.device = device
            timeView.device = device
        }
    }
    
    var model: DMVoiceTypeModel? {
        didSet {
            countView.model = model
            timeView.model = model
        }
    }
    
    var isLeft = true
    
    override func viewDidLoad() {
        super.viewDidLoad()

        createSubView()
        
        if model?.tscene?.type == "1" {
            rightBtnAction()
        } else {
            leftBtnAction()
        }
    }
    
    lazy var leftBtn: DMBgView = {
        let view = DMBgView()
        view.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(leftBtnAction))
        view.addGestureRecognizer(tap)
        return view
    }()
    
    lazy var leftlab = UILabel(text: "scene_edit_count".localized, font: .boldSystemFont(ofSize: 15), textColor: .white)


    lazy var rightBtn: DMBgView = {
        let view = DMBgView()
        view.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(rightBtnAction))
        view.addGestureRecognizer(tap)
        return view
    }()
    lazy var rightlab = UILabel(text: "scene_edit_time".localized, font: .boldSystemFont(ofSize: 15), textColor: .white)
    
    lazy var countView = DMSceneCountView()
    lazy var timeView = DMSceneTimeView()
}

extension DMSceneEditController {
    @objc func leftBtnAction() {
        isLeft = true
        leftBtn.backgroundColor = DM5390BC
        leftlab.textColor = .white
        
        rightBtn.backgroundColor = .white
        rightlab.textColor = DM5390BC
        
        countView.isHidden = false
        timeView.isHidden = true
    }
    
    @objc func rightBtnAction() {
        isLeft = false
        
        leftBtn.backgroundColor = .white
        leftlab.textColor = DM5390BC
        
        rightBtn.backgroundColor = DM5390BC
        rightlab.textColor = .white
        
        countView.isHidden = true
        timeView.isHidden = false
    }
}


extension DMSceneEditController {
    func createSubView() {
        title = "scene_edit".localized
        addBgView()
        
        leftlab.textAlignment = .center
        rightlab.textAlignment = .center

        view.addSubview(leftBtn)
        view.addSubview(rightBtn)
        
        view.addSubview(countView)
        view.addSubview(timeView)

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
        
        countView.snp.makeConstraints { make in
            make.top.equalTo(leftBtn.snp.bottom).offset(28)
            make.leading.bottom.trailing.equalToSuperview()
        }
        timeView.snp.makeConstraints { make in
            make.top.equalTo(leftBtn.snp.bottom).offset(28)
            make.leading.bottom.trailing.equalToSuperview()
        }
        
        countView.addSuccess = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        
        timeView.addSuccess = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
    }
}
