//
//  DMPhoneLoginView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/30.
//

import UIKit
import Alamofire

class DMPhoneLoginView: UIView {

    private var count: Int?
    private var timer: Timer?
    
    var codeUUid: String?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
                
        addSubview(phoneField)
        addSubview(codeField)
        addSubview(getCodeLabel)
        addSubview(getCodeBtn)

        phoneField.snp.makeConstraints { (make) in
            make.top.equalToSuperview().offset(8)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(52)
        }
        codeField.snp.makeConstraints { (make) in
            make.top.equalTo(phoneField.snp.bottom).offset(18)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(52)
        }
        
        getCodeLabel.snp.makeConstraints { (make) in
            make.top.equalTo(phoneField.snp.bottom).offset(18)
            make.trailing.equalToSuperview().offset(-46)
            make.width.equalTo(110)
            make.height.equalTo(52)
        }
        
        getCodeBtn.snp.makeConstraints { (make) in
            make.edges.equalTo(getCodeLabel.snp.edges)
        }
        
        phoneNumBecomeFirstResponder()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    let attrs = [
        NSAttributedString.Key.font: UIFont.systemFont(ofSize:16),
        NSAttributedString.Key.foregroundColor: DMD1D1D1
    ]
    
    /// phoneField
    lazy var phoneField : UITextField = {
        let textField = UITextField()
        textField.keyboardType = .phonePad;
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"login_mobile_num".localized, attributes: attrs)
        textField.clearButtonMode = .whileEditing
        textField.leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 15, height: 1))
        textField.leftViewMode = .always
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    /// codeField
    lazy var codeField : UITextField = {
        let textField = UITextField()
        textField.keyboardType = .numberPad
        if #available(iOS 12.0, *) {
            textField.textContentType = .oneTimeCode
        }
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"login_mobile_code".localized, attributes: attrs)
        textField.clearButtonMode = .whileEditing
        textField.leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 15, height: 1))
        textField.leftViewMode = .always
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    /// getCodeBtn
    lazy var getCodeBtn : UIButton = {
        let btn = UIButton()
        btn.addTarget(self, action: #selector(getCodeBtnAction), for: .touchUpInside)
        return btn
    }()
    /// getCodeLabel
    lazy var getCodeLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "login_get_code".localized
        label.textAlignment = isArabian() ? .left : .right
        return label
    }()
    
    deinit {
        self.timer?.invalidate()
        self.timer = nil
    }
}

extension DMPhoneLoginView {
    @objc func getCodeBtnAction() {
        if (phoneField.text == nil || phoneField.text?.isEmpty == true) {
            IDToast.id_show(msg: "login_mobile_num_toast".localized)
            return
        }
        if phoneField.text!.isPhoneNum == false {
            IDToast.id_show(msg: "login_mobile_num_correct_toast".localized)
            return
        }
        IDLoading.id_show(onView: self)
        
        let phoneNum = phoneField.text!.components(separatedBy: CharacterSet.whitespaces).joined(separator: "")
        DMNetManager.shared.post(postCode, params: ["mobile": phoneNum]) { data in
            if let model = DMCodeModel.deserialize(from: data) {
                if model.success == true {
                    self.codeUUid = model.uuid
                    self.countDown(timeout: 60)
                    self.codeField.becomeFirstResponder()
                } else {
                    if model.msg != nil {
                        IDToast.id_show(msg: (model.msg)!)
                    }
                }
            }
            IDLoading.id_dismiss()
        } failure: { error in
            IDToast.id_show(msg: "comm_failure".localized)
            IDLoading.id_dismiss()
        }
    }
    
    func countDown(timeout: Int) {
        self.count = timeout
        self.getCodeBtn.isEnabled = false

        if self.timer != nil {
            self.timer?.invalidate()
            self.timer = nil
        }
        weak var weakSelf = self
        self.timer = Timer.init(timeInterval: 1, repeats: true) { (time) in
            weakSelf?.timerFired()
        }
        RunLoop.current.add(self.timer!, forMode: .common)
        self.timer!.fire()
    }
    
    @objc func timerFired() {
        if self.count != 1 {
            self.count! -= 1
            let string = String(format: "%@(%ds)", "login_reget_code".localized, self.count ?? 0)
            self.getCodeLabel.text = string
        } else {
            self.timer?.invalidate()
            self.timer = nil
            self.getCodeBtn.isEnabled = true
            self.getCodeLabel.text = "login_get_code".localized
        }
    }
}

extension DMPhoneLoginView :UITextFieldDelegate {
    func phoneNumBecomeFirstResponder() {
        phoneField.becomeFirstResponder()
        codeField.resignFirstResponder()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        phoneField.resignFirstResponder()
        codeField.resignFirstResponder()
        return true
    }
}
