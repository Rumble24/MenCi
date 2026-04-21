//
//  DMDeviceInfoController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/7.
//

/*
 //   2.3 获取设备详细信息{id}
 let getDeviceInfo = "equipment/getInfo/"
 //   2.4 修改设备
 let postEditDevice = "equipment/edit"
 //   2.5 解绑设备{id}
 let getDeleteDevice = "equipment/delete/"
 //   2.7 还原设备{id}
 let getReductionDevice = "equipment/reduction/"
 */
import UIKit

class DMDeviceInfoController: DMBaseController {

    var model: DMDeviceModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        title = "main_deviceInfo_title".localized

        addBgView()
        
        addSubView()
        
        getDeviceInfoRequest()
        
        setDeviceInfo(model: self.model)
    }
    

    let topView = DMBgView()
    private lazy var headerImage = UIImageView(loacalImageStr: "main_device_info_img")
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = .mediumFont(ofSize: 18)
        return label
    }()
    private lazy var changeNameBtn : UIButton = {
        let btn = UIButton(imageStr: "main_device_info_name")
        btn.addTarget(self, action: #selector(changeNameBtnAction), for: .touchUpInside)
        return btn
    }()
    
    let recordView = DMBgView()
    lazy var recordLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = .mediumFont(ofSize: 18)
        label.textAlignment = isArabian() ? .right : .left
        label.text = "main_deviceInfo_record".localized
        return label
    }()
    lazy var rowImage = UIImageView(image: UIImage.flipped(name: "me_arrow"))
    
    let centerView = DMBgView()
    let idView = DMDeviceInfoView()
    let stateView = DMDeviceInfoView()
    let wifiView = DMDeviceInfoView()
    let dianchiView = DMDeviceInfoView()
    
    private lazy var resetBtn: UIButton = {
        let btn = UIButton(title: "main_deviceInfo_reset".localized, titleColor: .white, font: UIFont.systemFont(ofSize: 16, weight: .medium), bgColor: DMC6DEEE)
        btn.addTarget(self, action: #selector(resetBtnBtnAction), for: .touchUpInside)
        btn.layer.cornerRadius = 8
        btn.layer.masksToBounds = false
        btn.backgroundColor = DM5390BC
        return btn
    }()
    
    private lazy var deleteBtn: UIButton = {
        let btn = UIButton(title: "main_deviceInfo_delete".localized, titleColor: .white, font: UIFont.systemFont(ofSize: 16, weight: .medium), bgColor: DMC6DEEE)
        btn.addTarget(self, action: #selector(deleteBtnAction), for: .touchUpInside)
        btn.layer.cornerRadius = 8
        btn.layer.masksToBounds = false
        btn.backgroundColor = DM5390BC
        return btn
    }()
}


extension DMDeviceInfoController {
    func getDeviceInfoRequest() {
        guard let id = model?.id else {
            return
        }
        DMNetManager.shared.get(getDeviceInfo + "\(id)", params: nil) { data in
            if let model = DMDeviceInfoModel.deserialize(from: data) {
                if model.success == true {
                    self.setDeviceInfo(model: model.data)
                }
            }
        } failure: { error in
            
        }
    }
    
    // 电量（>=85:高电量、<85:低电量）
    func setDeviceInfo(model: DMDeviceModel?) {
        nameLabel.text = model?.name
        idView.recordLabel.text = model?.imsi
        stateView.recordLabel.text = model?.magneticState == "0" ? "main_deviceInfo_on".localized : "main_deviceInfo_off".localized
        var battery = ""
        let value = Int(model?.battery ?? "") ?? 0
        if value >= 85 {
            battery = "main_deviceInfo_high_battery".localized
        } else  {
            battery = "main_deviceInfo_low_battery".localized
        }
        wifiView.recordLabel.text = model?.wifiName
        dianchiView.recordLabel.text = battery
    }
    
    // 弹窗
    @objc func changeNameBtnAction() {
        IDDialog.id_showInput(msg: "", leftActionTitle: "comm_no".localized, rightActionTitle: "comm_yes".localized, rightHandler:  { str in
            if str.count == 0 {
                return
            }
            if str == self.nameLabel.text {
                return
            }
            guard let id = self.model?.id else {
                return
            }
            let params: [String : Any] = ["name":str,"id": id]
            DMNetManager.shared.post(postEditDevice, params: params) { data in
                if let model = DMBaseModel.deserialize(from: data) {
                    if model.success == true {
                        self.model?.name = str
                        self.nameLabel.text = str
                        IDToast.id_show(msg: "comm_success".localized)
                        NotificationCenter.default.post(name: Notification.Name(kDeviceInfoUpdate), object: nil,userInfo: nil)
                    } else if model.msg != nil {
                        IDToast.id_show(msg: (model.msg)!)
                    }
                }
            } failure: { error in
                
            }
        })
    }
    @objc func deleteBtnAction() {
        IDDialog.id_show(msg: "unbind_device_tip".localized, leftActionTitle: "comm_no".localized, rightActionTitle: "comm_yes".localized) {
        } rightHandler: {
            guard let id = self.model?.id else {
                return
            }
            let url = getDeleteDevice + "\(id)"
            DMNetManager.shared.get(url, params: nil) { data in
                if let model = DMBaseModel.deserialize(from: data) {
                    if model.success == true {
                        self.navigationController?.popViewController(animated: true)
                        IDToast.id_show(msg: "comm_success".localized)
                    } else if model.msg != nil {
                        IDToast.id_show(msg: (model.msg)!)
                    }
                }
            } failure: { error in
                
            }
        }
    }
    @objc func resetBtnBtnAction() {
        UIViewController.pushViewController(DMAddDeviceController(), animated: true)
    }
    @objc func logInfoAction() {
        let vc = DMLogInfoController()
        vc.model = self.model
        UIViewController.pushViewController(vc, animated: true)
    }
}


extension DMDeviceInfoController {
    func addSubView() {
        recordView.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(logInfoAction))
        recordView.addGestureRecognizer(tap)
        
        idView.nameLabel.text = "main_deviceInfo_deviceId".localized
        stateView.nameLabel.text = "main_deviceInfo_state".localized
        wifiView.nameLabel.text = "main_deviceInfo_wifi".localized
        dianchiView.nameLabel.text = "main_deviceInfo_dianchi".localized
        
        dianchiView.line.isHidden = true
        
        view.addSubview(topView)
        view.addSubview(recordView)
        view.addSubview(centerView)
        view.addSubview(resetBtn)
        view.addSubview(deleteBtn)
        
        topView.addSubview(headerImage)
        topView.addSubview(nameLabel)
        topView.addSubview(changeNameBtn)
        
        recordView.addSubview(recordLabel)
        recordView.addSubview(rowImage)
        
        centerView.addSubview(idView)
        centerView.addSubview(stateView)
        centerView.addSubview(wifiView)
        centerView.addSubview(dianchiView)
        
        
        topView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(kNaviHeight + 15)
            make.leading.equalToSuperview().offset(15)
            make.trailing.equalToSuperview().offset(-15)
            make.height.equalTo(84)
        }
        recordView.snp.makeConstraints { make in
            make.top.equalTo(topView.snp.bottom).offset(30)
            make.leading.equalToSuperview().offset(15)
            make.trailing.equalToSuperview().offset(-15)
            make.height.equalTo(46)
        }
        centerView.snp.makeConstraints { make in
            make.top.equalTo(recordView.snp.bottom).offset(14)
            make.leading.equalToSuperview().offset(15)
            make.trailing.equalToSuperview().offset(-15)
            make.height.equalTo(200)
        }
        resetBtn.snp.makeConstraints { make in
            make.top.equalTo(centerView.snp.bottom).offset(18)
            make.leading.equalToSuperview().offset(15)
            make.height.equalTo(46)
            make.width.equalTo((kScreenWidth - 45)/2.0)
        }
        deleteBtn.snp.makeConstraints { make in
            make.top.equalTo(centerView.snp.bottom).offset(18)
            make.trailing.equalToSuperview().offset(-15)
            make.height.equalTo(46)
            make.width.equalTo((kScreenWidth - 45)/2.0)
        }
        
        
        headerImage.snp.makeConstraints { (maker) in
            maker.centerY.equalToSuperview()
            maker.leading.equalToSuperview().offset(18)
            maker.width.equalTo(36)
            maker.height.equalTo(54)
        }
        nameLabel.snp.makeConstraints { (maker) in
            maker.leading.equalTo(headerImage.snp.trailing).offset(30)
            maker.centerY.equalTo(headerImage)
            maker.width.lessThanOrEqualTo(kScreenWidth - 100 - 18 - 8 - 16)
        }
        changeNameBtn.snp.makeConstraints { (maker) in
            maker.leading.equalTo(nameLabel.snp.trailing).offset(18)
            maker.centerY.equalTo(headerImage)
            maker.width.height.equalTo(18)
        }
        
        recordLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(18)
            make.centerY.equalToSuperview()
        }
        rowImage.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-18)
            make.centerY.equalToSuperview()
            make.width.equalTo(11)
            make.height.equalTo(19)
        }
        
        idView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(50)
        }
        stateView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(50)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(50)
        }
        wifiView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(100)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(50)
        }
        dianchiView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(150)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(50)
        }
    }
}
