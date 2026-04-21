//
//  DMMainCenterView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/29.
//

import UIKit
import MarqueeLabel

class DMMainCenterView: UIView {
    
    var labaT = 0
    var queeH = 20
    var titleT = 8
    var titleH = 30
    //
    var centerH = 0 + 20 + 8 + 30 + 4

    override init(frame: CGRect) {
        super.init(frame: frame)
        
        centerH = labaT + queeH + titleT + titleH + 8
        
        titleLabel.text = "main_center_title".localized
        endLabel.text = ""
        endLabel.textColor = DM5390BC
        addDeviceBtn.backgroundColor = DMFDFDFD
        addDeviceBtn.setImage(UIImage(named: "add_device_btn"), for: .normal)
        
        endLabel.animationDelay = 1
        endLabel.speed = .rate(30)
        
        addSubview(labaImage)
        addSubview(endLabel)
        
        addSubview(titleLabel)
        addSubview(addDeviceBtn)
        
        labaImage.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(labaT)
            make.leading.equalToSuperview().offset(16)
            make.height.width.equalTo(20)
        }
        endLabel.snp.makeConstraints { make in
            make.leading.equalTo(labaImage.snp.trailing).offset(14)
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalTo(labaImage)
            make.height.equalTo(queeH)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalToSuperview().offset(labaT + queeH + titleT)
            make.height.equalTo(titleH)
        }
        
        addDeviceBtn.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalTo(titleLabel)
            make.height.equalTo(30)
            make.width.equalTo(8 + 16 + 8 + 8 + "main_add_device".localized.width(font: UIFont.mediumFont(ofSize: 15)))
        }
        
        if isArabian() {
            endLabel.type = .rightLeft
        }
        if isArabian() {
            addDeviceBtn.imageEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)
        } else {
            addDeviceBtn.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 8)
        }
        
        getRollingNotificationsRequest()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    @objc func addDeviceBtnAction() {
        UIViewController.pushViewController(DMAddDeviceController(), animated: true)
    }
    
    private var labaImage = UIImageView(image: UIImage.flipped(name: "main_laba"))
    private var endLabel = MarqueeLabel()
    private var titleLabel = UILabel(text: "+0", font: .italicBoldFont(ofSize: 24), textColor: DM5390BC, textAlignment: .left)
    
    lazy var addDeviceBtn = UIButton(title: "main_add_device".localized,
                           titleColor: DM5390BC,
                           font: UIFont.mediumFont(ofSize: 15),
                           cornerRadius: 6,
                           target: self, action: #selector(addDeviceBtnAction))
    
    func getRollingNotificationsRequest() {
        DMNetManager.shared.get(getRollingNotifications, params: nil) { data in
            if let model = DMRollingReslutModel.deserialize(from: data) {
                if model.success == true {
                    self.endLabel.text = (model.data?.itemContent ?? "") + "    "
                }
            }
        } failure: { error in
            
        }
    }
}
