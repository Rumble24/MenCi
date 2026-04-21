//
//  DMPasswordController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/10.
//

import UIKit
import YYText

class DMPasswordController: DMBaseController {
    
    private var count: Int?
    private var timer: Timer?
    var codeUUid: String?
    
    var isForget = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if isForget {
            titleLabel.text = "login_forget_password".localized
        } else {
            titleLabel.text = "change_password_title".localized
        }
        
        let bg = UIView()
        bg.backgroundColor = UIColor.dm_blendedColor(colors1: DMB4C8D6, colors2: .white, size: kScreenBounds.size)
        view.addSubview(bg)
        bg.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        view.addSubview(closeBtn)
        view.addSubview(titleLabel)
        
        view.addSubview(passwordField)
        view.addSubview(passwordAgainField)
        view.addSubview(phoneField)
        view.addSubview(codeField)
        view.addSubview(getCodeLabel)
        
        view.addSubview(loginBtn)

        let titleLabelTop = kAdaptNaviHeight > 20 ? 54 : 34
        let phoneFieldTop = kAdaptNaviHeight > 20 ? 70 : 40
        
        closeBtn.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(kAdaptNaviHeight)
            make.leading.equalToSuperview().offset(6)
            make.height.width.equalTo(44)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(closeBtn.snp.bottom).offset(titleLabelTop)
            make.centerX.equalToSuperview()
            make.height.equalTo(36)
        }
        
        passwordField.snp.makeConstraints { (make) in
            make.top.equalTo(titleLabel.snp.bottom).offset(phoneFieldTop)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(52)
        }
        passwordAgainField.snp.makeConstraints { (make) in
            make.top.equalTo(passwordField.snp.bottom).offset(18)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(52)
        }
        phoneField.snp.makeConstraints { (make) in
            make.top.equalTo(passwordAgainField.snp.bottom).offset(18)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(52)
        }
        codeField.snp.makeConstraints { (make) in
            make.top.equalTo(phoneField.snp.bottom).offset(18)
            make.leading.equalToSuperview().offset(20)
            make.width.equalTo(kScreenWidth - 155 - 20)
            make.height.equalTo(52)
        }
        getCodeLabel.snp.makeConstraints { (make) in
            make.top.equalTo(phoneField.snp.bottom).offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.width.equalTo(120)
            make.height.equalTo(48)
        }
        
        loginBtn.snp.makeConstraints { (make) in
            make.top.equalTo(codeField.snp.bottom).offset(38)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(48)
        }
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 0.25) {
            self.phoneNumBecomeFirstResponder()
        }
    }
    
    let attrs = [
        NSAttributedString.Key.font: UIFont.systemFont(ofSize:16),
        NSAttributedString.Key.foregroundColor: DMD1D1D1]
    
    /// getCodeBtn
    private lazy var closeBtn : UIButton = {
        let btn = UIButton(type: .custom)
        btn.setImage(UIImage.flipped(name: "common_back")?.withRenderingMode(.alwaysOriginal), for: .normal)
        btn.addTarget(self, action: #selector(closeBtnAction), for: .touchUpInside)
        return btn
    }()
    private var titleLabel = UILabel(font: .systemFont(ofSize: 32, weight: .medium), textColor: DM4787B5)
    
    private lazy var passwordField : UITextField = {
        let textField = UITextField()
        textField.keyboardType = .phonePad;
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"login_password_placeholder".localized, attributes: attrs)
        
        textField.clearButtonMode = .whileEditing
        
        let leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 12 + 20 + 20, height: 52))
        let img = UIImageView(loacalImageStr: "register_password")
        img.frame = CGRect(x: 12, y: 16, width: 18, height: 20)
        leftView.addSubview(img)
        textField.leftView = leftView
        textField.leftViewMode = .always
        
        textField.isSecureTextEntry = true
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    private lazy var passwordAgainField : UITextField = {
        let textField = UITextField()
        textField.keyboardType = .phonePad;
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"register_password_ensure".localized, attributes: attrs)
        
        textField.clearButtonMode = .whileEditing
        
        let leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 12 + 20 + 20, height: 52))
        let img = UIImageView(loacalImageStr: "register_password")
        img.frame = CGRect(x: 12, y: 16, width: 18, height: 20)
        leftView.addSubview(img)
        textField.leftView = leftView
        textField.leftViewMode = .always

        textField.isSecureTextEntry = true
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    private lazy var phoneField : UITextField = {
        let textField = UITextField()
        textField.keyboardType = .phonePad;
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"register_phone_or_email".localized, attributes: attrs)
        
        textField.clearButtonMode = .whileEditing
        let leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 12 + 20 + 20, height: 52))
        let img = UIImageView(loacalImageStr: "register_phone")
        img.frame = CGRect(x: 12, y: 15, width: 16, height: 22)
        leftView.addSubview(img)
        textField.leftView = leftView
        textField.leftViewMode = .always
        
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    /// codeField
    private lazy var codeField : UITextField = {
        let textField = UITextField()
        textField.keyboardType = .numberPad
        if #available(iOS 12.0, *) {
            textField.textContentType = .oneTimeCode
        }
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"login_mobile_code".localized, attributes: attrs)
        
        textField.clearButtonMode = .whileEditing
        
        let leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 12 + 20 + 20, height: 52))
        let img = UIImageView(loacalImageStr: "register_code")
        img.frame = CGRect(x: 12, y: 16, width: 18, height: 20)
        leftView.addSubview(img)
        textField.leftView = leftView
        textField.leftViewMode = .always
        
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    
    /// getCodeLabel
    private lazy var getCodeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "login_get_code".localized
        label.textAlignment = NSTextAlignment.center
        label.layer.cornerRadius = 24
        label.backgroundColor = DM89BBDF
        label.layer.masksToBounds = true
        
        label.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(getCodeBtnAction))
        label.addGestureRecognizer(tap)
        return label
    }()
    
    private lazy var loginBtn: UIButton = {
        let btn = UIButton(title: "comm_yes".localized, titleColor: .white, font: UIFont.systemFont(ofSize: 15, weight: .medium), bgColor: DM89BBDF, cornerRadius: 24)
        btn.addTarget(self, action: #selector(registerBtnAction), for: .touchUpInside)
        return btn
    }()
}

extension DMPasswordController {
    @objc func closeBtnAction() {
        self.navigationController?.popViewController(animated: true)
    }
    @objc func registerBtnAction() {
        if (isBlank(str: passwordField.text) || isBlank(str: passwordAgainField.text)) {
            IDToast.id_show(msg: "login_password_placeholder".localized)
            return
        }
        if (passwordField.text != passwordAgainField.text) {
            IDToast.id_show(msg: "register_password_toast".localized)
            return
        }
        if (isBlank(str: phoneField.text)) {
            IDToast.id_show(msg: "login_mobile_num_toast".localized)
            return
        }
        if phoneField.text!.isPhoneNum == false && phoneField.text!.validateEmail() == false {
            IDToast.id_show(msg: "login_mobile_num_correct_toast".localized)
            return
        }
        if (isBlank(str: codeField.text)) {
            IDToast.id_show(msg: "login_mobile_code_toast".localized)
            return
        }
        
        loginBtn.isEnabled = false
        IDLoading.id_show(onView: self.view)
        let params = [
            "password": passwordField.text!,
            "mobile": phoneField.text!,
            "smsCode": codeField.text!,
            "uuid": codeUUid ?? ""
        ]
        let url = isForget ? postForgotPwd : postSmsUpdatePwd
        DMNetManager.shared.post(url, params: params) { data in
            if let model = DMBaseModel.deserialize(from: data) {
                if model.success == true {
                    IDToast.id_show(msg: "comm_success".localized)
                    self.closeBtnAction()
                } else {
                    if model.msg != nil {
                        IDToast.id_show(msg: (model.msg)!)
                    }
                }
            }
            IDLoading.id_dismiss()
            self.loginBtn.isEnabled = true
        } failure: { error in
            IDToast.id_show(msg: "register_toast_fail".localized)
            IDLoading.id_dismiss()
            self.loginBtn.isEnabled = false
        }
    }
}



// 获取验证码
extension DMPasswordController :UITextFieldDelegate {
    @objc func getCodeBtnAction() {
        if (phoneField.text == nil || phoneField.text?.isEmpty == true) {
            IDToast.id_show(msg: "login_mobile_num_toast".localized)
            return
        }
        IDLoading.id_show(onView: self.view)
        
        let phoneNum = phoneField.text
        DMNetManager.shared.post(postCode, params: ["mobile": phoneNum!]) { data in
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
            IDLoading.id_dismiss()
        }
    }
    func countDown(timeout: Int) {
        self.count = timeout
        self.getCodeLabel.isUserInteractionEnabled = false
        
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
    
    func timerFired() {
        if self.count != 1 {
            self.count! -= 1
            let string = String(format: "%@(%ds)", "login_reget_code".localized, self.count ?? 0)
            self.getCodeLabel.text = string
        } else {
            self.timer?.invalidate()
            self.timer = nil
            self.getCodeLabel.isUserInteractionEnabled = true
            self.getCodeLabel.text = "login_get_code".localized
        }
    }
    func phoneNumBecomeFirstResponder() {
        passwordField.becomeFirstResponder()
        passwordAgainField.resignFirstResponder()
        phoneField.resignFirstResponder()
        codeField.resignFirstResponder()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        passwordField.resignFirstResponder()
        passwordAgainField.resignFirstResponder()
        phoneField.resignFirstResponder()
        codeField.resignFirstResponder()
        return true
    }
}



