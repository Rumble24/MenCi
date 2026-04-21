//
//  DMChooseAddressPopView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/10.
//

import UIKit

class DMChooseAddressPopView: UIView {
    
    var area: [DMAreaChildModel]?
    var device: DMDeviceModel?
    var  isWeater: Bool = true
    
    
    var scene: DMDeviceSceneModel? {
        didSet {
            addressLab.text = scene?.seat
            countLab.text = "\(scene?.loops ?? "1")"
            num = Int(scene?.loops ?? "1") ?? 1
        }
    }
    weak var popView: SLSlidePopView?
    var num:Int = 1
    
    static func showChooseAddressPopView(scene: DMDeviceSceneModel?,model: DMDeviceModel?, isWeater: Bool = true) -> DMChooseAddressPopView {
        var h = 462 + kAdaptTabHeight
        if isZhLang() == false { h = 300 + kAdaptTabHeight }
        let content = DMChooseAddressPopView.init(frame: CGRect(x: 0, y: kScreenHeight - h, width: kScreenWidth, height: h))
        let popView = SLSlidePopView.init(frame: kScreenBounds, contentView: content)
        popView.contentDragDismissEnable = false
        popView.hasMaskBackgroundColor = true
        popView.showFrom(fromView: getRootControllerView(), completion: nil)
        content.popView = popView
        content.scene = scene
        content.device = model
        content.isWeater = isWeater
        return content
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        backgroundColor = .white
        layer.mask = CALayer.dm_clipCornerLayer(corner: [.topLeft,.topRight], cornerRadius: kPopViewRadius, frame: self.bounds)
        
        addressView.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(chooseAddressBtnAction))
        addressView.addGestureRecognizer(tap)
        
        countLab.textAlignment = .center
        countTitle.numberOfLines = 0
        
        addSubview(topLine)
        addSubview(addressTitle)
        addSubview(addressView)
        addressView.addSubview(addressImg)
        addressView.addSubview(addressLab)
        addressView.addSubview(arrowImg)
        addSubview(addressLine)
        
        addSubview(countView)
        countView.addSubview(countTitle)
        countView.addSubview(lessBtn)
        countView.addSubview(countLab)
        countView.addSubview(addBtn)
        addSubview(countLine)

        addSubview(cancleBtn)
        addSubview(okBtn)
        
        topLine.snp.makeConstraints { make in
            make.width.equalTo(100)
            make.height.equalTo(5)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(12)
        }
        addressTitle.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(65)
            make.leading.equalToSuperview().offset(30)
        }
        addressView.snp.makeConstraints { make in
            make.top.equalTo(addressTitle.snp.bottom)
            make.leading.equalToSuperview().offset(30)
            make.trailing.equalToSuperview().offset(-30)
            make.height.equalTo(70)
        }
        addressLine.snp.makeConstraints { make in
            make.top.equalTo(addressView.snp.bottom)
            make.leading.equalToSuperview().offset(30)
            make.trailing.equalToSuperview().offset(-30)
            make.height.equalTo(1)
        }
        
        if isZhLang() {
            countView.snp.makeConstraints { make in
                make.top.equalTo(addressLine.snp.bottom)
                make.leading.equalToSuperview().offset(30)
                make.trailing.equalToSuperview().offset(-30)
                make.height.equalTo(84)
            }
        } else {
            countView.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(65)
                make.leading.equalToSuperview().offset(30)
                make.trailing.equalToSuperview().offset(-30)
                make.height.equalTo(84)
            }
        }

        countLine.snp.makeConstraints { make in
            make.top.equalTo(countView.snp.bottom)
            make.leading.equalToSuperview().offset(30)
            make.trailing.equalToSuperview().offset(-30)
            make.height.equalTo(1)
        }
        cancleBtn.snp.makeConstraints { make in
            make.top.equalTo(countLine.snp.bottom).offset(74)
            make.leading.equalToSuperview().offset(37 * kWRadio)
            make.width.equalTo(114 * kWRadio)
            make.height.equalTo(48)
        }
        okBtn.snp.makeConstraints { make in
            make.top.equalTo(countLine.snp.bottom).offset(74)
            make.leading.equalTo(cancleBtn.snp.trailing).offset(32 * kWRadio)
            make.width.equalTo(154 * kWRadio)
            make.height.equalTo(48)
        }
        
        addressImg.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(37)
            make.width.equalTo(17)
            make.height.equalTo(23)
        }
        addressLab.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(addressImg.snp.trailing).offset(21)
        }
        arrowImg.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.width.equalTo(21)
            make.height.equalTo(18)
            make.trailing.equalToSuperview().offset(-42)
        }
        
        
        countTitle.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview()
            make.trailing.equalTo(lessBtn.snp.leading).offset(-4)
        }
        lessBtn.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalTo(countLab.snp.leading).offset(-3)
            make.width.height.equalTo(28)
        }
        countLab.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalTo(addBtn.snp.leading).offset(-3)
            make.width.equalTo(52)
            make.height.equalTo(28)
        }
        addBtn.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().offset(-51)
            make.width.height.equalTo(28)
        }
        if isZhLang() {
            getAreaRequest()
        } else {
            addressTitle.isHidden = true
            addressView.isHidden = true
            addressLine.isHidden = true
        }
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    lazy var topLine = UIView(bgColor: UIColor(hexString: "#5390BC", alpha: 0.3), cornerRadius: 2.5)

    lazy var addressTitle = UILabel(text: "address_pop_address".localized ,font: .boldSystemFont(ofSize: 15), textColor: DM5390BC)
    let addressView = UIView()
    let addressImg = UIImageView(loacalImageStr: "main_address_icon")
    lazy var addressLab = UILabel(text: "" ,font: .boldSystemFont(ofSize: 18), textColor: UIColor(hexString: "#0F0F0F", alpha: 0.7))
    let arrowImg = UIImageView(loacalImageStr: "main_address_arrow")
    lazy var addressLine = UIView(bgColor: UIColor(hexString: "#5390BC", alpha: 0.3))
    
    
    let countView = UIView()
    lazy var countTitle = UILabel(text: "address_pop_count".localized ,font: .boldSystemFont(ofSize: 15), textColor: DM5390BC)
    private lazy var lessBtn = UIButton(
        title: "-",
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 15),
        bgColor: DMF5F5F5,
        cornerRadius: 3,
        target: self, action: #selector(lessBtnAction)
    )
    lazy var countLab = UILabel(font: .mediumFont(ofSize: 15), textColor: DM5390BC, bgColor: DMF5F5F5, cornerRadius: 3)
    private lazy var addBtn = UIButton(
        title: "+",
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 15),
        bgColor: DMF5F5F5,
        cornerRadius: 3,
        target: self, action: #selector(addBtnAction)
    )
    lazy var countLine = UIView(bgColor: UIColor(hexString: "#5390BC", alpha: 0.3))
    
    
    private lazy var cancleBtn = UIButton(
        title: "comm_no".localized,
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 13),
        bgColor: UIColor(hexString: "#F1F3F4"),
        cornerRadius: 5,
        target: self, action: #selector(cancleBtnAction)
    )
    
    private lazy var okBtn = UIButton(
        title: "comm_yes".localized,
        titleColor: .white,
        font: UIFont.mediumFont(ofSize: 13),
        bgColor: DM5390BC,
        cornerRadius: 5,
        target: self, action: #selector(okBtnAction)
    )
    
    @objc func chooseAddressBtnAction() {
        if isZhLang() == false { return }
        if let _ = self.area {
            self.showLocationPicker()
        } else {
            getAreaRequest(show: true)
        }
    }
    
    // "seat": "天津市,天津市,和平区",      // 地址（格式：省，市，县）
    @objc func lessBtnAction() {
        if num == 1 {
            return
        }
        num = num - 1
        self.countLab.text = "\(num)"
    }
    @objc func addBtnAction() {
        num = num + 1
        self.countLab.text = "\(num)"
    }
    @objc func cancleBtnAction() {
        popView?.dismiss()
    }
    @objc func okBtnAction() {
        popView?.dismiss()
        guard let id = self.scene?.id else {
            return
        }
        var params: [String : Any] = [
            "characteristic":"0",
            "equipmentId": self.device?.id ?? 0,
            "id": id,
            "loops": num,
            "seat": self.scene?.seat ?? "",
            "voiceId": self.scene?.voiceId ?? 0,
            "weatherLimitIdentification": self.isWeater ? "0" : "1",
        ]
        if isZhLang() {
            guard let area = self.addressLab.text else {
                return
            }
            params["seat"] = area
        }
        DMNetManager.shared.post(postEditScene, params: params) { data in
            if let model = DMBaseModel.deserialize(from: data) {
                if model.success == true {
                    self.scene?.loops = "\(self.num)"
                    if isZhLang() {
                        self.scene?.seat = params["seat"] as? String
                    }
                    IDToast.id_show(msg: "comm_success".localized)
                } else if let msg = model.msg {
                    IDToast.id_show(msg: msg)
                }
            }
        } failure: { error in
            IDToast.id_show(msg: "comm_failure".localized)
        }
    }
    
    func getAreaRequest(show: Bool = false) {
        if let data = DMAppManager.shared.area {
            self.area = data
            if show { self.showLocationPicker() }
            return
        }
        DMNetManager.shared.get(getArea, params: nil) { data in
            if let model = DMAreaModel.deserialize(from: data) {
                if let data = model.data {
                    self.area = data
                    DMAppManager.shared.area = data
                    if show { self.showLocationPicker() }
                }
            }
        } failure: { error in
            
        }
    }
    
    func showLocationPicker() {
        let popView = DMLocationPicker.showDMLocationPickerView()
        popView.data = self.area
        popView.sucessReturnB = { [weak self] (date: String) in
            self?.addressLab.text = date
        }
    }
}
