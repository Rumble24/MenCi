//
//  DMChooseTimePopView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/11.
//

import UIKit

// postEditScene
class DMChooseTimePopView: UIView {
    
    let startTimeStr = "time_pop_start".localized
    let endTimeStr = "time_pop_end".localized
    
    var startDate = ""
    var endDate = ""
    
    weak var popView: SLSlidePopView?
    var num:Int = 0
    var model: DMDeviceSceneModel? {
        didSet {
            if let start = model?.startTime {
                startLab.text = startTimeStr + start
                startDate = start
            }
            if let end = model?.endTime {
                endLab.text = endTimeStr + end
                endDate = end
            }
        }
    }
    var device: DMDeviceModel?

    static func showChooseTimePopView(scene: DMDeviceSceneModel?, device: DMDeviceModel?) -> DMChooseTimePopView {
        let h = 144 + 60 + kAdaptTabHeight
        let content = DMChooseTimePopView.init(frame: CGRect(x: 0, y: kScreenHeight - h, width: kScreenWidth, height: h))
        let popView = SLSlidePopView.init(frame: kScreenBounds, contentView: content)
        popView.contentDragDismissEnable = false
        popView.hasMaskBackgroundColor = true
        popView.showFrom(fromView: getRootControllerView(), completion: nil)
        content.popView = popView
        content.model = scene
        content.device = device
        return content
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        backgroundColor = .white
        layer.mask = CALayer.dm_clipCornerLayer(corner: [.topLeft,.topRight], cornerRadius: kPopViewRadius, frame: self.bounds)
        
        addSubview(topLine)
        
        addSubview(startLab)
        addSubview(endLab)
        
        addSubview(cancleBtn)
        addSubview(okBtn)
        
        topLine.snp.makeConstraints { make in
            make.width.equalTo(100)
            make.height.equalTo(5)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(12)
        }
        startLab.snp.makeConstraints { make in
            make.top.equalTo(topLine.snp.bottom).offset(10)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(48)
        }
        endLab.snp.makeConstraints { make in
            make.top.equalTo(startLab.snp.bottom).offset(10)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(48)
        }
        
        cancleBtn.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-kAdaptTabHeight)
            make.leading.equalToSuperview().offset(37 * kWRadio)
            make.width.equalTo(114 * kWRadio)
            make.height.equalTo(48)
        }
        okBtn.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-kAdaptTabHeight)
            make.leading.equalTo(cancleBtn.snp.trailing).offset(32 * kWRadio)
            make.width.equalTo(154 * kWRadio)
            make.height.equalTo(48)
        }
        
        startLab.isUserInteractionEnabled = true
        let tap1 = UITapGestureRecognizer.init(target: self, action: #selector(startBtnAction))
        startLab.addGestureRecognizer(tap1)
        
        endLab.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(endBtnAction))
        endLab.addGestureRecognizer(tap)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    lazy var topLine = UIView(bgColor: UIColor(hexString: "#5390BC", alpha: 0.3), cornerRadius: 2.5)

    lazy var startLab = UILabel(text: startTimeStr ,font: .boldSystemFont(ofSize: 15), textColor: DM5390BC)
    lazy var endLab = UILabel(text: endTimeStr ,font: .boldSystemFont(ofSize: 15), textColor: DM5390BC)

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
    
    @objc func startBtnAction() {
        let pickView = DMDatePickerView.showDatePickerView(type: .KDatePickerHourAndMin, selectRow: startDate)
        pickView.sucessReturnB = { [weak self] (date: String) in
            if self?.isCanSetStartTime(date: date) == true {
                self?.startDate = date
                self?.startLab.text = (self?.startTimeStr ?? "") + date
            }
        }
    }
    
    @objc func endBtnAction() {
        let pickView = DMDatePickerView.showDatePickerView(type: .KDatePickerHourAndMin, selectRow: endDate)
        pickView.sucessReturnB = {[weak self] (date: String) in
            if self?.isCanSetEndTime(date: date) == true {
                self?.endDate = date
                self?.endLab.text = (self?.endTimeStr ?? "") + date
            }
        }
    }
    
    func isCanSetStartTime(date: String) -> Bool {
        if self.endDate.isEmpty {
            return true
        }
        let startTime = Int(date.replacingOccurrences(of: ":", with: "")) ?? 0
        let endTime = Int(endDate.replacingOccurrences(of: ":", with: "")) ?? 0
        return endTime > startTime
    }
    
    func isCanSetEndTime(date: String) -> Bool {
        if self.startDate.isEmpty {
            return true
        }
        let startTime = Int(startDate.replacingOccurrences(of: ":", with: "")) ?? 0
        let endTime = Int(date.replacingOccurrences(of: ":", with: "")) ?? 0
        return endTime > startTime
    }
    
    @objc func cancleBtnAction() {
        popView?.dismiss()
    }
    @objc func okBtnAction() {
        popView?.dismiss()
        guard let id = self.model?.id else {
            return
        }
        let params: [String : Any] = [
            "id": id,
            "startTime": self.startDate,
            "endTime": self.endDate,
            "characteristic":"0",
            "equipmentId": self.device?.id ?? 0,
        ]
        DMNetManager.shared.post(postEditScene, params: params) { data in
            if let model = DMBaseModel.deserialize(from: data) {
                if model.success == true {
                    self.model?.startTime = self.startDate
                    self.model?.endTime = self.endDate
                    IDToast.id_show(msg: "comm_success".localized)
                } else if let msg = model.msg {
                    IDToast.id_show(msg: msg)
                }
            }
        } failure: { error in
            IDToast.id_show(msg: "comm_failure".localized)
        }
    }
}
